// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script, console} from "forge-std/Script.sol";

interface IERC3009 {
    function transferWithAuthorization(
        address from,
        address to,
        uint256 value,
        uint256 validAfter,
        uint256 validBefore,
        bytes32 nonce,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external;

    function DOMAIN_SEPARATOR() external view returns (bytes32);
    function balanceOf(address account) external view returns (uint256);
}

contract TransferWithAuthorization is Script {
    address public constant USDC = 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238;
    address public constant FROM = 0x48500Ec6139aFE5fB06C9A0050faab7165cD0Beb;
    address public constant TO = 0x11D890A52eD86b5eFb8c7BE5ddf4784c157c90F6;
    uint256 public constant VALUE = 1_000_000;

    bytes32 public constant TRANSFER_WITH_AUTHORIZATION_TYPEHASH =
        keccak256("TransferWithAuthorization(address from,address to,uint256 value,uint256 validAfter,uint256 validBefore,bytes32 nonce)");

    function run() external {
        uint256 signerKey = vm.envUint("PRIVATE_KEY");
        uint256 validAfter = 0;
        uint256 validBefore = block.timestamp + 1 hours;
        bytes32 nonce = keccak256(abi.encodePacked("eip3009-nonce-1", FROM, block.timestamp));

        bytes32 structHash = keccak256(
            abi.encode(TRANSFER_WITH_AUTHORIZATION_TYPEHASH, FROM, TO, VALUE, validAfter, validBefore, nonce)
        );
        bytes32 domainSeparator = IERC3009(USDC).DOMAIN_SEPARATOR();
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", domainSeparator, structHash));

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, digest);

        console.log("Signer (Acc1):", FROM);
        console.log("Receiver (Acc3):", TO);
        console.log("Value (1 USDC):", VALUE);

        vm.startBroadcast();
        IERC3009(USDC).transferWithAuthorization(FROM, TO, VALUE, validAfter, validBefore, nonce, v, r, s);
        vm.stopBroadcast();
    }
}