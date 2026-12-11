// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/DynamicToken.sol";

contract DynamicTokenTest is Test {
    DynamicToken public token;
    address public owner = makeAddr("owner");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    function setUp() public {
        token = new DynamicToken("AG Token", "AG", 18, 6000000, owner);
    }

    function testOwnerHasFullSupply() public view {
        assertEq(token.balanceOf(owner), 6000000 ether);
        assertEq(token.totalSupply(), 6000000 ether);
    }

    function testTransferBetweenWallets() public {
        vm.prank(owner);
        token.transfer(alice, 100 ether);
        assertEq(token.balanceOf(alice), 100 ether);
        assertEq(token.balanceOf(owner), 6000000 ether - 100 ether);
    }

    function testApproveAndTransferFrom() public {
        vm.prank(owner);
        token.approve(alice, 50 ether);
        assertEq(token.allowance(owner, alice), 50 ether);

        vm.prank(alice);
        token.transferFrom(owner, bob, 50 ether);
        assertEq(token.balanceOf(bob), 50 ether);
        assertEq(token.allowance(owner, alice), 0);
    }

    function testTransferMoreThanBalanceReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        token.transfer(bob, 1 ether);
    }
}
