// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/DynamicToken.sol";
import "../src/DynamicNFT.sol";
import "../src/DynamicShop.sol";

contract DeployMarketplace is Script {
    function run() external returns (address, address, address) {
        vm.startBroadcast();
        DynamicToken token = new DynamicToken("AG Token", "AG", 18, 6000000, msg.sender);
        DynamicNFT nft = new DynamicNFT("AG NFT", "AGN", 100, msg.sender);
        DynamicShop shop = new DynamicShop(address(token), address(nft), 5 * 10 ** 18, msg.sender);
        nft.transferOwnership(address(shop));
        vm.stopBroadcast();
        return (address(token), address(nft), address(shop));
    }
}
