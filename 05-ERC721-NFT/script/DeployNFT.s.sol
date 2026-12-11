// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/DynamicNFT.sol";

contract DeployNFT is Script {
    function run() external returns (address) {
        vm.startBroadcast();
        DynamicNFT nft = new DynamicNFT("AG NFT", "AGN", 100, msg.sender);
        vm.stopBroadcast();
        return address(nft);
    }
}
