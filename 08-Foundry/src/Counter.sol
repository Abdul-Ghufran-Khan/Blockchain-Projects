// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

error CounterUnderflow();

contract Counter {
    uint256 public number;

    event NumberChanged(uint256 newNumber);

    function setNumber(uint256 newNumber) public {
        number = newNumber;
        emit NumberChanged(newNumber);
    }

    function increment() public {
        number++;
        emit NumberChanged(number);
    }

    function decrement() public {
        if (number == 0) revert CounterUnderflow();
        number--;
        emit NumberChanged(number);
    }
}
