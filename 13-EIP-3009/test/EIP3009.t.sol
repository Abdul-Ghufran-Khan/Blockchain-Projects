// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Test} from "forge-std/Test.sol";
import {MockUSDC3009} from "../src/MockUSDC3009.sol";

contract EIP3009Test is Test {
    MockUSDC3009 public token;
    uint256 public holderKey = 0xA11CE;
    address public holder;
    address public relayer = makeAddr("relayer");
    address public recipient = makeAddr("recipient");
    uint256 public constant VALUE = 1_000_000; // 1 USDC, 6 decimals

    function setUp() public {
        token = new MockUSDC3009();
        holder = vm.addr(holderKey);
        token.mint(holder, 10_000_000);
    }

    function signAuthorization(
        uint256 signerKey,
        address from,
        address to,
        uint256 value,
        uint256 validAfter,
        uint256 validBefore,
        bytes32 nonce
    ) public view returns (uint8 v, bytes32 r, bytes32 s) {
        bytes32 structHash = keccak256(
            abi.encode(token.TRANSFER_WITH_AUTHORIZATION_TYPEHASH(), from, to, value, validAfter, validBefore, nonce)
        );
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", token.DOMAIN_SEPARATOR(), structHash));
        return vm.sign(signerKey, digest);
    }

    function testRelayerSubmitsAndRecipientGetsUSDC() public {
        bytes32 nonce = keccak256("nonce-1");
        uint256 validBefore = block.timestamp + 1 hours;
        (uint8 v, bytes32 r, bytes32 s) = signAuthorization(holderKey, holder, recipient, VALUE, 0, validBefore, nonce);
        vm.prank(relayer);
        token.transferWithAuthorization(holder, recipient, VALUE, 0, validBefore, nonce, v, r, s);
        assertEq(token.balanceOf(recipient), VALUE);
        assertEq(token.balanceOf(holder), 10_000_000 - VALUE);
        assertTrue(token.authorizationState(holder, nonce));
    }

    function testAuthorizationWorksOnlyOnce() public {
        bytes32 nonce = keccak256("nonce-2");
        uint256 validBefore = block.timestamp + 1 hours;
        (uint8 v, bytes32 r, bytes32 s) = signAuthorization(holderKey, holder, recipient, VALUE, 0, validBefore, nonce);
        vm.prank(relayer);
        token.transferWithAuthorization(holder, recipient, VALUE, 0, validBefore, nonce, v, r, s);
        vm.prank(relayer);
        vm.expectRevert("authorization already used");
        token.transferWithAuthorization(holder, recipient, VALUE, 0, validBefore, nonce, v, r, s);
    }

    function testExpiredAuthorizationReverts() public {
        bytes32 nonce = keccak256("nonce-3");
        uint256 validBefore = block.timestamp + 1 hours;
        (uint8 v, bytes32 r, bytes32 s) = signAuthorization(holderKey, holder, recipient, VALUE, 0, validBefore, nonce);
        vm.warp(validBefore + 1);
        vm.prank(relayer);
        vm.expectRevert("authorization expired");
        token.transferWithAuthorization(holder, recipient, VALUE, 0, validBefore, nonce, v, r, s);
    }

    function testNotYetValidAuthorizationReverts() public {
        bytes32 nonce = keccak256("nonce-4");
        uint256 validAfter = block.timestamp + 1 hours;
        uint256 validBefore = block.timestamp + 2 hours;
        (uint8 v, bytes32 r, bytes32 s) =
            signAuthorization(holderKey, holder, recipient, VALUE, validAfter, validBefore, nonce);
        vm.prank(relayer);
        vm.expectRevert("authorization not yet valid");
        token.transferWithAuthorization(holder, recipient, VALUE, validAfter, validBefore, nonce, v, r, s);
    }

    function testWrongSignerReverts() public {
        bytes32 nonce = keccak256("nonce-5");
        uint256 validBefore = block.timestamp + 1 hours;
        (uint8 v, bytes32 r, bytes32 s) = signAuthorization(0xB0B, holder, recipient, VALUE, 0, validBefore, nonce);
        vm.prank(relayer);
        vm.expectRevert("invalid signature");
        token.transferWithAuthorization(holder, recipient, VALUE, 0, validBefore, nonce, v, r, s);
    }
}
