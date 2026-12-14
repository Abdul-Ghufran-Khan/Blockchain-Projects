// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/StablecoinEngineV1.sol";
import "../src/StablecoinEngineV2.sol";

contract UpgradeToV2 is Script {
    address public constant PROXY = address(0);

    function run() external returns (address) {
        require(PROXY != address(0), "Set PROXY address first");
        vm.startBroadcast();
        StablecoinEngineV2 v2 = new StablecoinEngineV2();
        StablecoinEngineV1(PROXY).upgradeToAndCall(address(v2), "");
        vm.stopBroadcast();
        return address(v2);
    }
}
