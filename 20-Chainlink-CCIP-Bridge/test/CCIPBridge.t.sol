// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/CCIPTokenSender.sol";
import "../src/CCIPTokenReceiver.sol";
import "./mocks/MockToken.sol";
import "./mocks/MockCCIPRouter.sol";

contract CCIPBridgeTest is Test {
    uint64 public constant DESTINATION = 3478487238524512106;
    MockToken public token;
    MockToken public link;
    MockCCIPRouter public router;
    CCIPTokenSender public sender;
    CCIPTokenReceiver public receiver;
    address public user = makeAddr("user");

    function setUp() public {
        token = new MockToken("Test Token", "TT");
        link = new MockToken("Chainlink", "LINK");
        router = new MockCCIPRouter();
        sender = new CCIPTokenSender(address(router), address(link));
        receiver = new CCIPTokenReceiver(address(router));
        sender.setAllowedDestination(DESTINATION, true);
        token.mint(user, 100 ether);
        link.mint(user, 10 ether);
    }

    function testSendTokenThroughCCIP() public {
        vm.startPrank(user);
        token.approve(address(sender), 10 ether);
        link.approve(address(sender), 1 ether);
        bytes32 messageId = sender.sendToken(DESTINATION, address(receiver), address(token), 10 ether);
        vm.stopPrank();

        assertTrue(messageId != bytes32(0));
        assertEq(token.balanceOf(address(receiver)), 10 ether);
        assertEq(token.balanceOf(user), 90 ether);
        assertEq(link.balanceOf(user), 9 ether);
        assertEq(receiver.lastMessageId(), messageId);
        assertEq(receiver.lastToken(), address(token));
        assertEq(receiver.lastAmount(), 10 ether);
    }

    function testDestinationNotAllowedReverts() public {
        vm.startPrank(user);
        token.approve(address(sender), 10 ether);
        link.approve(address(sender), 1 ether);
        vm.expectRevert("Destination not allowed");
        sender.sendToken(123, address(receiver), address(token), 10 ether);
        vm.stopPrank();
    }

    function testZeroAmountReverts() public {
        vm.prank(user);
        vm.expectRevert("Amount must be greater than zero");
        sender.sendToken(DESTINATION, address(receiver), address(token), 0);
    }

    function testOnlyOwnerCanAllowDestination() public {
        vm.prank(user);
        vm.expectRevert();
        sender.setAllowedDestination(123, true);
    }
}
