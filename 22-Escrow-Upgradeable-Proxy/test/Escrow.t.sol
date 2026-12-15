// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import "../src/EscrowV1.sol";
import "../src/EscrowV2.sol";

contract EscrowTest is Test {
    ERC1967Proxy public proxy;
    EscrowV1 public escrow;
    address public buyer = makeAddr("buyer");
    address public seller = makeAddr("seller");
    address public arbitrator = makeAddr("arbitrator");

    function setUp() public {
        EscrowV1 v1 = new EscrowV1();
        bytes memory data = abi.encodeWithSignature("initialize()");
        proxy = new ERC1967Proxy(address(v1), data);
        escrow = EscrowV1(address(proxy));
        vm.deal(buyer, 10 ether);
    }

    function _createAndFund() internal returns (uint256 id) {
        vm.startPrank(buyer);
        id = escrow.createEscrow(seller, arbitrator, 1 ether);
        escrow.depositFunds{value: 1 ether}(id);
        vm.stopPrank();
    }

    function testCreateAndDeposit() public {
        uint256 id = _createAndFund();
        EscrowV1.Escrow memory e = escrow.getEscrow(id);
        assertEq(e.buyer, buyer);
        assertEq(e.seller, seller);
        assertEq(e.amount, 1 ether);
        assertEq(uint256(e.state), uint256(EscrowV1.State.Funded));
        assertEq(address(proxy).balance, 1 ether);
    }

    function testAcceptAndReleaseToSeller() public {
        uint256 id = _createAndFund();
        vm.prank(seller);
        escrow.acceptEscrow(id);
        uint256 before = seller.balance;
        vm.prank(buyer);
        escrow.releaseFunds(id);
        assertEq(seller.balance, before + 1 ether);
        assertEq(uint256(escrow.getEscrow(id).state), uint256(EscrowV1.State.Released));
    }

    function testRefundBuyerBeforeAcceptance() public {
        uint256 id = _createAndFund();
        uint256 before = buyer.balance;
        vm.prank(buyer);
        escrow.refundBuyer(id);
        assertEq(buyer.balance, before + 1 ether);
        assertEq(uint256(escrow.getEscrow(id).state), uint256(EscrowV1.State.Refunded));
    }

    function testDisputeResolvedToSeller() public {
        uint256 id = _createAndFund();
        vm.prank(seller);
        escrow.acceptEscrow(id);
        vm.prank(buyer);
        escrow.raiseDispute(id);
        uint256 before = seller.balance;
        vm.prank(arbitrator);
        escrow.resolveDispute(id, true);
        assertEq(seller.balance, before + 1 ether);
    }

    function testDisputeResolvedToBuyer() public {
        uint256 id = _createAndFund();
        vm.prank(seller);
        escrow.raiseDispute(id);
        uint256 before = buyer.balance;
        vm.prank(arbitrator);
        escrow.resolveDispute(id, false);
        assertEq(buyer.balance, before + 1 ether);
        assertEq(uint256(escrow.getEscrow(id).state), uint256(EscrowV1.State.Refunded));
    }

    function testOnlyArbitratorCanResolve() public {
        uint256 id = _createAndFund();
        vm.prank(buyer);
        escrow.raiseDispute(id);
        vm.prank(buyer);
        vm.expectRevert("Only arbitrator can resolve");
        escrow.resolveDispute(id, true);
    }

    function testWrongDepositAmountReverts() public {
        vm.startPrank(buyer);
        uint256 id = escrow.createEscrow(seller, arbitrator, 1 ether);
        vm.expectRevert("Deposit must equal escrow amount");
        escrow.depositFunds{value: 0.5 ether}(id);
        vm.stopPrank();
    }

    function testUpgradeToV2KeepsProxyAndEscrow() public {
        uint256 id = _createAndFund();
        address proxyAddress = address(proxy);
        EscrowV2 v2 = new EscrowV2();
        escrow.upgradeToAndCall(address(v2), "");
        EscrowV2 escrowV2 = EscrowV2(address(proxy));
        assertEq(address(proxy), proxyAddress);
        assertEq(escrowV2.version(), 2);
        assertEq(escrowV2.getEscrowCount(), 1);
        assertEq(escrowV2.getEscrow(id).amount, 1 ether);
        assertEq(address(proxy).balance, 1 ether);
    }
}
