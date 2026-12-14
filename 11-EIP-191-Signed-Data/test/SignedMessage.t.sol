// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/SignedMessage.sol";

contract SignedMessageTest is Test {
    SignedMessage public signedMessage;
    uint256 public signerKey = 0xA11CE;
    address public signer;

    function setUp() public {
        signedMessage = new SignedMessage();
        signer = vm.addr(signerKey);
    }

    function _sign(string memory message) internal view returns (bytes memory) {
        bytes32 hash = signedMessage.getEthSignedMessageHash(
            signedMessage.getMessageHash(message)
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, hash);
        return abi.encodePacked(r, s, v);
    }

    function testVerifyCorrectSignature() public view {
        bytes memory signature = _sign("Hello Blockchain");
        assertTrue(signedMessage.verify("Hello Blockchain", signature, signer));
        assertEq(signedMessage.recoverSigner("Hello Blockchain", signature), signer);
    }

    function testChangedWordFails() public view {
        bytes memory signature = _sign("Hello Blockchain");
        assertFalse(signedMessage.verify("Hello Blockchains", signature, signer));
        assertTrue(
            signedMessage.recoverSigner("Hello Blockchains", signature) != signer
        );
    }

    function testWrongExpectedSignerFails() public {
        bytes memory signature = _sign("Hello Blockchain");
        address other = makeAddr("other");
        assertFalse(signedMessage.verify("Hello Blockchain", signature, other));
    }

    function testInvalidSignatureLengthReverts() public {
        bytes memory bad = hex"1234";
        vm.expectRevert("Invalid signature length");
        signedMessage.verify("Hello Blockchain", bad, signer);
    }
}
