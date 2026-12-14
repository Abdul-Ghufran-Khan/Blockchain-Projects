// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "./BridgeToken.sol";

contract CustomBridge is Ownable {
    BridgeToken public token;
    address public relayer;
    uint256 public nonce;
    mapping(bytes32 => bool) public processedTransfers;

    event BridgeBurn(
        bytes32 indexed transferId,
        address indexed sender,
        uint256 destinationChainId,
        address recipient,
        uint256 amount
    );
    event BridgeMint(bytes32 indexed transferId, address indexed recipient, uint256 amount);
    event RelayerUpdated(address indexed relayer);

    modifier onlyRelayer() {
        require(msg.sender == relayer, "Only relayer");
        _;
    }

    constructor(address _token, address _relayer) Ownable(msg.sender) {
        token = BridgeToken(_token);
        relayer = _relayer;
    }

    function setRelayer(address _relayer) external onlyOwner {
        require(_relayer != address(0), "Relayer cannot be zero");
        relayer = _relayer;
        emit RelayerUpdated(_relayer);
    }

    function burnForBridge(uint256 destinationChainId, address recipient, uint256 amount)
        external
        returns (bytes32 transferId)
    {
        require(recipient != address(0), "Recipient cannot be zero");
        require(amount > 0, "Amount must be greater than zero");
        nonce++;
        transferId = keccak256(
            abi.encodePacked(block.chainid, destinationChainId, msg.sender, recipient, amount, nonce)
        );
        token.burn(msg.sender, amount);
        emit BridgeBurn(transferId, msg.sender, destinationChainId, recipient, amount);
    }

    function mintFromBridge(bytes32 transferId, address recipient, uint256 amount) external onlyRelayer {
        require(recipient != address(0), "Recipient cannot be zero");
        require(amount > 0, "Amount must be greater than zero");
        require(!processedTransfers[transferId], "Transfer already processed");
        processedTransfers[transferId] = true;
        token.mint(recipient, amount);
        emit BridgeMint(transferId, recipient, amount);
    }
}
