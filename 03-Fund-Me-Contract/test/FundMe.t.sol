// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {MockV3Aggregator} from "./mocks/MockV3Aggregator.sol";

contract FundMeTest is Test {
    FundMe public fundMe;
    MockV3Aggregator public mockPriceFeed;

    address public USER = makeAddr("user");
    uint256 public constant SEND_VALUE = 0.1 ether;
    uint256 public constant STARTING_BALANCE = 10 ether;

    function setUp() public {
        // Mock ETH price: $2000, 8 decimals
        mockPriceFeed = new MockV3Aggregator(8, 2000e8);
        fundMe = new FundMe(address(mockPriceFeed));
        vm.deal(USER, STARTING_BALANCE);
    }

    function testMinimumUsdIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsDeployer() public view {
        assertEq(fundMe.i_owner(), address(this));
    }

    function testFundFailsWithoutEnoughEth() public {
        vm.expectRevert();
        fundMe.fund();
    }

    function testFundUpdatesAmountFunded() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        assertEq(fundMe.addressToAmountFunded(USER), SEND_VALUE);
    }

    function testFundAddsFunderToArray() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        assertEq(fundMe.funders(0), USER);
    }

    function testOnlyOwnerCanWithdraw() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        vm.prank(USER);
        vm.expectRevert();
        fundMe.withdraw();
    }

    function testWithdrawWithSingleFunder() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        uint256 startingOwnerBalance = address(this).balance;
        fundMe.withdraw();
        assertEq(address(fundMe).balance, 0);
        assertEq(address(this).balance, startingOwnerBalance + SEND_VALUE);
    }

    function testWithdrawWithMultipleFunders() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        for (uint160 i = 1; i < 10; i++) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }
        uint256 startingOwnerBalance = address(this).balance;
        fundMe.withdraw();
        assertEq(address(fundMe).balance, 0);
        assertEq(address(this).balance, startingOwnerBalance + SEND_VALUE * 10);
    }

    receive() external payable {}
}
