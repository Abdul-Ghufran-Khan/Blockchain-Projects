// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/MarketplaceFactory.sol";

contract DeployFactory is Script {
    function run() external returns (address) {
        vm.startBroadcast();
        MarketplaceFactory factory = new MarketplaceFactory();
        vm.stopBroadcast();
        return address(factory);
    }
}
