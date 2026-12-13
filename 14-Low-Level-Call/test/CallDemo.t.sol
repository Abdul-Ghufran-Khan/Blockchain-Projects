// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {CallDemo} from "../src/CallDemo.sol";
import {Receiver} from "../src/Receiver.sol";

contract CallDemoTest is Test {
    CallDemo public callDemo;
    Receiver public receiver;

    function setUp() public {
        callDemo = new CallDemo();
        receiver = new Receiver();
    }

    function testCallSetNumberUpdatesReceiverStorage() public {
        bool success = callDemo.callSetNumber(address(receiver), 42);
        assertTrue(success);
        assertEq(receiver.number(), 42);
    }

    function testCallSetMessageUpdatesReceiverStorage() public {
        bool success = callDemo.callSetMessage(address(receiver), "hello");
        assertTrue(success);
        assertEq(receiver.message(), "hello");
    }

    function testCallGetNumberReadsReturnedData() public {
        callDemo.callSetNumber(address(receiver), 7);
        (bool success, uint256 value) = callDemo.callGetNumber(address(receiver));
        assertTrue(success);
        assertEq(value, 7);
    }

    function testCallMissingFunctionSuccessFlagIsFalse() public {
        bool success = callDemo.callMissingFunction(address(receiver));
        assertFalse(success);
    }

    function testSendEthWithCall() public {
        vm.deal(address(this), 1 ether);
        bool success = callDemo.sendEth{value: 0.5 ether}(payable(address(receiver)));
        assertTrue(success);
        assertEq(address(receiver).balance, 0.5 ether);
    }
}
