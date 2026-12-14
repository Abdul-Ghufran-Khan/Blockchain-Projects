// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Logic — code that runs inside another contract's storage via delegatecall
/// @notice Storage layout MUST match the first slots of DelegatecallCaller:
///         slot 0 = number, slot 1 = lastCaller. If the order changes,
///         delegatecall writes into the wrong slot of the caller.
contract Logic {
    // slot 0
    uint256 public number;
    // slot 1
    address public lastCaller;

    function setNumber(uint256 _number) external {
        number = _number;
        lastCaller = msg.sender;
    }

    function fail() external pure {
        revert("Logic failed");
    }
}

/// @title DelegatecallCaller — borrows Logic's code, keeps its own storage
contract DelegatecallCaller {
    // slot 0 — same position as Logic.number
    uint256 public number;
    // slot 1 — same position as Logic.lastCaller
    address public lastCaller;
    // slot 2 — only in this contract; Logic never touches it
    address public logic;
    // slot 3 — only in this contract; Logic never touches it
    address public owner;

    event LogicUpdated(address indexed oldLogic, address indexed newLogic);
    event Executed(bytes data);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    constructor(address _logic) {
        require(_logic != address(0), "Zero logic address");
        logic = _logic;
        owner = msg.sender;
    }

    /// @notice delegatecall: Logic's code runs, but THIS contract's storage
    ///         changes, and msg.sender stays the original caller.
    function setNumberViaDelegatecall(uint256 _number) external {
        (bool success, bytes memory returnData) =
            logic.delegatecall(abi.encodeWithSignature("setNumber(uint256)", _number));
        if (!success) {
            _bubbleRevert(returnData);
        }
    }

    /// @notice Normal call, only for comparison: Logic's own storage changes,
    ///         and inside Logic msg.sender is this contract.
    function setNumberViaCall(uint256 _number) external {
        (bool success, bytes memory returnData) =
            logic.call(abi.encodeWithSignature("setNumber(uint256)", _number));
        if (!success) {
            _bubbleRevert(returnData);
        }
    }

    /// @notice Generic delegatecall. Owner only, because borrowed code can
    ///         rewrite this contract's storage — never let strangers choose it.
    function execute(bytes calldata data) external onlyOwner returns (bytes memory) {
        (bool success, bytes memory returnData) = logic.delegatecall(data);
        if (!success) {
            _bubbleRevert(returnData);
        }
        emit Executed(data);
        return returnData;
    }

    function setLogic(address _logic) external onlyOwner {
        require(_logic != address(0), "Zero logic address");
        emit LogicUpdated(logic, _logic);
        logic = _logic;
    }

    function _bubbleRevert(bytes memory returnData) internal pure {
        if (returnData.length > 0) {
            assembly {
                revert(add(returnData, 0x20), mload(returnData))
            }
        }
        revert("Delegatecall failed");
    }
}
