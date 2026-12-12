// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {SimpleStorage} from "../src/SimpleStorage.sol";
import {AddFiveStorage} from "../src/AddFiveStorage.sol";
import {StorageFactory} from "../src/StorageFactory.sol";

contract SimpleStorageTest is Test {
    SimpleStorage public simpleStorage;
    AddFiveStorage public addFiveStorage;
    StorageFactory public storageFactory;

    event ValueUpdated(uint256 newValue);

    function setUp() public {
        simpleStorage = new SimpleStorage();
        addFiveStorage = new AddFiveStorage();
        storageFactory = new StorageFactory();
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

    function testAddPerson() public {
        simpleStorage.addPerson("Abdul", 10);
        assertEq(simpleStorage.nameToFavoriteNumber("Abdul"), 10);
    }

    function testAddFiveStorageAddsFive() public {
        addFiveStorage.store(10);
        assertEq(addFiveStorage.retrieve(), 15);
    }

    function testStorageFactoryStoreAndGet() public {
        storageFactory.createSimpleStorageContract();
        storageFactory.sfStore(0, 99);
        assertEq(storageFactory.sfGet(0), 99);
    }

    function testSfGetOutOfBoundsReverts() public {
        vm.expectRevert();
        storageFactory.sfGet(0);
    }
}
