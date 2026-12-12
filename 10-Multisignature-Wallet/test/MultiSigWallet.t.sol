// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Test} from "forge-std/Test.sol";
import {MultiSigWallet} from "../src/MultiSigWallet.sol";

contract MultiSigWalletTest is Test {
    MultiSigWallet public wallet;
    address public owner1 = makeAddr("owner1");
    address public owner2 = makeAddr("owner2");
    address public owner3 = makeAddr("owner3");
    address public recipient = makeAddr("recipient");
    address public outsider = makeAddr("outsider");

    function setUp() public {
        address[] memory owners = new address[](3);
        owners[0] = owner1;
        owners[1] = owner2;
        owners[2] = owner3;
        wallet = new MultiSigWallet(owners, 2);
        vm.deal(address(wallet), 10 ether);
    }

    function submitPayment() public returns (uint256) {
        vm.prank(owner1);
        return wallet.submitTransaction(recipient, 1 ether, "");
    }

    function testThreeOwnersAndTwoConfirmationsRequired() public {
        assertEq(wallet.getOwners().length, 3);
        assertEq(wallet.numConfirmationsRequired(), 2);
        assertTrue(wallet.isOwner(owner1));
        assertTrue(wallet.isOwner(owner2));
        assertTrue(wallet.isOwner(owner3));
    }

    function testNonOwnerCannotSubmit() public {
        vm.prank(outsider);
        vm.expectRevert("not owner");
        wallet.submitTransaction(recipient, 1 ether, "");
    }

    function testOneApprovalIsNotEnough() public {
        uint256 txIndex = submitPayment();
        vm.prank(owner1);
        wallet.confirmTransaction(txIndex);
        vm.prank(owner1);
        vm.expectRevert("cannot execute tx");
        wallet.executeTransaction(txIndex);
    }

    function testTwoApprovalsExecutePayment() public {
        uint256 txIndex = submitPayment();
        vm.prank(owner1);
        wallet.confirmTransaction(txIndex);
        vm.prank(owner2);
        wallet.confirmTransaction(txIndex);
        uint256 recipientBefore = recipient.balance;
        vm.prank(owner3);
        wallet.executeTransaction(txIndex);
        assertEq(recipient.balance, recipientBefore + 1 ether);
        (,,, bool executed, uint256 numConfirmations) = wallet.getTransaction(txIndex);
        assertTrue(executed);
        assertEq(numConfirmations, 2);
    }

    function testPaymentExecutesOnlyOnce() public {
        uint256 txIndex = submitPayment();
        vm.prank(owner1);
        wallet.confirmTransaction(txIndex);
        vm.prank(owner2);
        wallet.confirmTransaction(txIndex);
        vm.prank(owner1);
        wallet.executeTransaction(txIndex);
        vm.prank(owner2);
        vm.expectRevert("tx already executed");
        wallet.executeTransaction(txIndex);
    }

    function testSameOwnerCannotConfirmTwice() public {
        uint256 txIndex = submitPayment();
        vm.prank(owner1);
        wallet.confirmTransaction(txIndex);
        vm.prank(owner1);
        vm.expectRevert("tx already confirmed");
        wallet.confirmTransaction(txIndex);
    }

    function testRevokeConfirmation() public {
        uint256 txIndex = submitPayment();
        vm.prank(owner1);
        wallet.confirmTransaction(txIndex);
        vm.prank(owner1);
        wallet.revokeConfirmation(txIndex);
        (,,,, uint256 numConfirmations) = wallet.getTransaction(txIndex);
        assertEq(numConfirmations, 0);
        assertFalse(wallet.isConfirmed(txIndex, owner1));
    }
}
