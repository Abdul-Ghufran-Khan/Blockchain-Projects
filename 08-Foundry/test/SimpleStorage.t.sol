// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {SimpleStorage, InvalidNumber} from "../src/SimpleStorage.sol";

contract SimpleStorageTest is Test {
    SimpleStorage public simpleStorage;

    event ValueUpdated(uint256 newValue);

    function setUp() public {
        simpleStorage = new SimpleStorage();
    }

    function testStoreAndRetrieve() public {
        simpleStorage.store(42);
        assertEq(simpleStorage.retrieve(), 42);
    }

    function testStoreEmitsEvent() public {
        vm.expectEmit(false, false, false, true);
        emit ValueUpdated(7);
        simpleStorage.store(7);
    }

    function testStoreZeroReverts() public {
        vm.expectRevert(InvalidNumber.selector);
        simpleStorage.store(0);
    }

    function testAddPerson() public {
        simpleStorage.addPerson("Abdul", 10);
        assertEq(simpleStorage.nameToFavoriteNumber("Abdul"), 10);
    }
}
