// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {Counter, CounterUnderflow} from "../src/Counter.sol";

contract CounterTest is Test {
    Counter public counter;

    event NumberChanged(uint256 newNumber);

    function setUp() public {
        counter = new Counter();
        counter.setNumber(0);
    }

    function testSetNumber() public {
        counter.setNumber(42);
        assertEq(counter.number(), 42);
    }

    function testIncrement() public {
        counter.increment();
        assertEq(counter.number(), 1);
    }

    function testIncrementEmitsEvent() public {
        vm.expectEmit(false, false, false, true);
        emit NumberChanged(1);
        counter.increment();
    }

    function testDecrementFromZeroReverts() public {
        vm.expectRevert(CounterUnderflow.selector);
        counter.decrement();
    }
}
