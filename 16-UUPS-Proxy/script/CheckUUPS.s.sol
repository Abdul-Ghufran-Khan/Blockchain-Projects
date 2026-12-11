// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {BoxV2} from "../src/BoxV2.sol";

contract CheckUUPS is Script {
    address public constant PROXY = 0x425D26125aeD98193A5125FF87E16dA5E7BbFc2e;

    function run() external {
        BoxV2 box = BoxV2(PROXY);
        console.log("Number after upgrade:", box.number());
        vm.startBroadcast();
        box.increment();
        vm.stopBroadcast();
        console.log("Number after increment:", box.number());
    }
}