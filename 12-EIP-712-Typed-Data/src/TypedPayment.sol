// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TypedPayment {
    bytes32 public constant DOMAIN_TYPEHASH = keccak256(
        "EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"
    );
    bytes32 public constant PAYMENT_TYPEHASH =
        keccak256("Payment(address recipient,uint256 amount)");

    string public name = "TypedPayment";
    string public version = "1";

    function domainSeparator() public view returns (bytes32) {
        return keccak256(
            abi.encode(
                DOMAIN_TYPEHASH,
                keccak256(bytes(name)),
                keccak256(bytes(version)),
                block.chainid,
                address(this)
            )
        );
    }

    function hashPayment(address recipient, uint256 amount) public view returns (bytes32) {
        bytes32 structHash = keccak256(abi.encode(PAYMENT_TYPEHASH, recipient, amount));
        return keccak256(abi.encodePacked("\x19\x01", domainSeparator(), structHash));
    }

    function recoverSigner(address recipient, uint256 amount, bytes memory signature)
        public
        view
        returns (address)
    {
        (bytes32 r, bytes32 s, uint8 v) = _splitSignature(signature);
        return ecrecover(hashPayment(recipient, amount), v, r, s);
    }

    function verify(
        address recipient,
        uint256 amount,
        bytes memory signature,
        address expectedSigner
    ) public view returns (bool) {
        return recoverSigner(recipient, amount, signature) == expectedSigner;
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
