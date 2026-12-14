// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Delegatecall.sol";

contract DelegatecallTest is Test {
    Logic logic;
    DelegatecallCaller caller;
    address user = address(0xA11CE);
    address stranger = address(0xB0B);

    function setUp() public {
        logic = new Logic();
        caller = new DelegatecallCaller(address(logic));
    }

    function testDelegatecallChangesCallerStorageNotLogic() public {
        caller.setNumberViaDelegatecall(42);
        assertEq(caller.number(), 42);
        assertEq(logic.number(), 0);
    }

    function testDelegatecallKeepsOriginalMsgSender() public {
        vm.prank(user);
        caller.setNumberViaDelegatecall(7);
        // Logic's code saw the user, not the caller contract.
        assertEq(caller.lastCaller(), user);
    }

    function testNormalCallChangesLogicStorageNotCaller() public {
        caller.setNumberViaCall(99);
        assertEq(logic.number(), 99);
        assertEq(caller.number(), 0);
        // Inside Logic, msg.sender was the caller contract.
        assertEq(logic.lastCaller(), address(caller));
    }

    function testExecuteRunsLogicCodeInCallerStorage() public {
        caller.execute(abi.encodeWithSignature("setNumber(uint256)", 123));
        assertEq(caller.number(), 123);
        assertEq(logic.number(), 0);
    }

    function testRevertFromLogicBubblesUp() public {
        vm.expectRevert("Logic failed");
        caller.execute(abi.encodeWithSignature("fail()"));
    }

    function testOnlyOwnerCanExecuteAndSetLogic() public {
        vm.prank(stranger);
        vm.expectRevert("Not owner");
        caller.execute(abi.encodeWithSignature("setNumber(uint256)", 1));

        vm.prank(stranger);
        vm.expectRevert("Not owner");
        caller.setLogic(address(logic));
    }

    function testZeroLogicAddressReverts() public {
        vm.expectRevert("Zero logic address");
        new DelegatecallCaller(address(0));

        vm.expectRevert("Zero logic address");
        caller.setLogic(address(0));
    }
}
