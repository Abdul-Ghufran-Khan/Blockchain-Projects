// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/BridgeToken.sol";
import "../src/CustomBridge.sol";

contract CustomBridgeTest is Test {
    BridgeToken public sourceToken;
    BridgeToken public destToken;
    CustomBridge public sourceBridge;
    CustomBridge public destBridge;
    address public user = makeAddr("user");
    address public recipient = makeAddr("recipient");
    address public relayer = makeAddr("relayer");

    function setUp() public {
        sourceToken = new BridgeToken();
        destToken = new BridgeToken();
        sourceBridge = new CustomBridge(address(sourceToken), relayer);
        destBridge = new CustomBridge(address(destToken), relayer);
        sourceToken.transferOwnership(address(sourceBridge));
        destToken.transferOwnership(address(destBridge));

        vm.prank(address(sourceBridge));
        sourceToken.mint(user, 100 ether);
    }

    function testBurnOnSourceAndMintOnDestination() public {
        vm.prank(user);
        bytes32 transferId = sourceBridge.burnForBridge(11155111, recipient, 10 ether);
        assertEq(sourceToken.balanceOf(user), 90 ether);

        vm.prank(relayer);
        destBridge.mintFromBridge(transferId, recipient, 10 ether);
        assertEq(destToken.balanceOf(recipient), 10 ether);
        assertTrue(destBridge.processedTransfers(transferId));
    }

    function testSameTransferIdCannotBeProcessedTwice() public {
        vm.prank(user);
        bytes32 transferId = sourceBridge.burnForBridge(11155111, recipient, 10 ether);

        vm.startPrank(relayer);
        destBridge.mintFromBridge(transferId, recipient, 10 ether);
        vm.expectRevert("Transfer already processed");
        destBridge.mintFromBridge(transferId, recipient, 10 ether);
        vm.stopPrank();
        assertEq(destToken.balanceOf(recipient), 10 ether);
    }

    function testOnlyRelayerCanMint() public {
        vm.prank(user);
        vm.expectRevert("Only relayer");
        destBridge.mintFromBridge(bytes32(uint256(1)), recipient, 10 ether);
    }

    function testBurnMoreThanBalanceReverts() public {
        vm.prank(user);
        vm.expectRevert();
        sourceBridge.burnForBridge(11155111, recipient, 101 ether);
    }

    function testZeroAmountReverts() public {
        vm.prank(user);
        vm.expectRevert("Amount must be greater than zero");
        sourceBridge.burnForBridge(11155111, recipient, 0);
    }
}
