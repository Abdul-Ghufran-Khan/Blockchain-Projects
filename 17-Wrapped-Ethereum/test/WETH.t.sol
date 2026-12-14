// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/WETH.sol";

contract WETHTest is Test {
    WETH public weth;
    address public user = makeAddr("user");

    function setUp() public {
        weth = new WETH();
        vm.deal(user, 10 ether);
    }

    function testDepositMintsOneToOne() public {
        vm.prank(user);
        weth.deposit{value: 1 ether}();
        assertEq(weth.balanceOf(user), 1 ether);
        assertEq(address(weth).balance, 1 ether);
        assertEq(weth.totalSupply(), 1 ether);
    }

    function testWithdrawPartBurnsAndReturnsETH() public {
        vm.startPrank(user);
        weth.deposit{value: 1 ether}();
        uint256 ethBefore = user.balance;
        weth.withdraw(0.4 ether);
        vm.stopPrank();
        assertEq(weth.balanceOf(user), 0.6 ether);
        assertEq(user.balance, ethBefore + 0.4 ether);
        assertEq(address(weth).balance, 0.6 ether);
        assertEq(weth.totalSupply(), 0.6 ether);
    }

    function testSendETHDirectlyWraps() public {
        vm.prank(user);
        (bool success,) = address(weth).call{value: 2 ether}("");
        assertTrue(success);
        assertEq(weth.balanceOf(user), 2 ether);
    }

    function testTransferWETH() public {
        address other = makeAddr("other");
        vm.startPrank(user);
        weth.deposit{value: 1 ether}();
        weth.transfer(other, 0.25 ether);
        vm.stopPrank();
        assertEq(weth.balanceOf(other), 0.25 ether);
        assertEq(weth.balanceOf(user), 0.75 ether);
    }

    function testWithdrawMoreThanBalanceReverts() public {
        vm.startPrank(user);
        weth.deposit{value: 1 ether}();
        vm.expectRevert();
        weth.withdraw(2 ether);
        vm.stopPrank();
    }

    function testDepositZeroReverts() public {
        vm.prank(user);
        vm.expectRevert("Send ETH to wrap");
        weth.deposit{value: 0}();
    }
}
