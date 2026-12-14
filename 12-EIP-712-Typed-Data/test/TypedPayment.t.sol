// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/TypedPayment.sol";

contract TypedPaymentTest is Test {
    TypedPayment public typedPayment;
    uint256 public signerKey = 0xA11CE;
    address public signer;
    address public recipient = makeAddr("recipient");
    uint256 public amount = 100;

    function setUp() public {
        typedPayment = new TypedPayment();
        signer = vm.addr(signerKey);
    }

    function _sign(address to, uint256 amt) internal view returns (bytes memory) {
        bytes32 digest = typedPayment.hashPayment(to, amt);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, digest);
        return abi.encodePacked(r, s, v);
    }

    function testVerifyCorrectPayment() public view {
        bytes memory signature = _sign(recipient, amount);
        assertTrue(typedPayment.verify(recipient, amount, signature, signer));
        assertEq(typedPayment.recoverSigner(recipient, amount, signature), signer);
    }

    function testChangedAmountFails() public view {
        bytes memory signature = _sign(recipient, amount);
        assertFalse(typedPayment.verify(recipient, 200, signature, signer));
    }

    function testChangedRecipientFails() public {
        bytes memory signature = _sign(recipient, amount);
        address other = makeAddr("other");
        assertFalse(typedPayment.verify(other, amount, signature, signer));
    }

    function testWrongExpectedSignerFails() public {
        bytes memory signature = _sign(recipient, amount);
        address other = makeAddr("other");
        assertFalse(typedPayment.verify(recipient, amount, signature, other));
    }

    function testInvalidSignatureLengthReverts() public {
        bytes memory bad = hex"1234";
        vm.expectRevert("Invalid signature length");
        typedPayment.verify(recipient, amount, bad, signer);
    }
}
