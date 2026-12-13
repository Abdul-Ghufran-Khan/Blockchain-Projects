// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CallDemo {
    function sendEth(address payable to) public payable returns (bool) {
        (bool success,) = to.call{value: msg.value}("");
        require(success, "ETH send fail");
        return success;
    }

    function callSetNumber(address receiver, uint256 _number) public returns (bool) {
        bytes memory data = abi.encodeWithSignature("setNumber(uint256)", _number);
        (bool success,) = receiver.call(data);
        require(success, "call fail");
        return success;
    }

    function callSetMessage(address receiver, string memory _message) public returns (bool) {
        bytes memory data = abi.encodeWithSignature("setMessage(string)", _message);
        (bool success,) = receiver.call(data);
        require(success, "call fail");
        return success;
    }

    /// @notice Calls getNumber() on the Receiver with a low-level call,
    ///         checks the success flag, and decodes the returned data.
    function callGetNumber(address receiver) public returns (bool success, uint256 value) {
        bytes memory data = abi.encodeWithSignature("getNumber()");
        bytes memory returnData;
        (success, returnData) = receiver.call(data);
        require(success, "call fail");
        value = abi.decode(returnData, (uint256));
    }

    /// @notice Calls a function that does not exist, to show the success flag is false.
    function callMissingFunction(address receiver) public returns (bool success) {
        bytes memory data = abi.encodeWithSignature("doesNotExist()");
        (success,) = receiver.call(data);
    }
}
