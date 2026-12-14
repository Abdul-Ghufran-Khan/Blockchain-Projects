// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SignedMessage {
    function getMessageHash(string memory message) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(message));
    }

    function getEthSignedMessageHash(bytes32 messageHash) public pure returns (bytes32) {
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", messageHash));
    }

    function recoverSigner(string memory message, bytes memory signature)
        public
        pure
        returns (address)
    {
        bytes32 ethSignedHash = getEthSignedMessageHash(getMessageHash(message));
        (bytes32 r, bytes32 s, uint8 v) = _splitSignature(signature);
        return ecrecover(ethSignedHash, v, r, s);
    }

    function verify(string memory message, bytes memory signature, address expectedSigner)
        public
        pure
        returns (bool)
    {
        return recoverSigner(message, signature) == expectedSigner;
    }

    function _splitSignature(bytes memory signature)
        internal
        pure
        returns (bytes32 r, bytes32 s, uint8 v)
    {
        require(signature.length == 65, "Invalid signature length");
        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }
    }
}
