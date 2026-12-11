// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {BoxV1} from "../src/BoxV1.sol";
import {BoxV2} from "../src/BoxV2.sol";

contract UpgradeUUPS is Script {
    address public constant PROXY = 0x425D26125aeD98193A5125FF87E16dA5E7BbFc2e;

    function run() external {
        vm.startBroadcast();
        BoxV2 v2 = new BoxV2();
        BoxV1(PROXY).upgradeTo(address(v2));
        vm.stopBroadcast();
        console.log("BoxV2:", address(v2));
        console.log("Proxy upgraded:", PROXY);
    }
}