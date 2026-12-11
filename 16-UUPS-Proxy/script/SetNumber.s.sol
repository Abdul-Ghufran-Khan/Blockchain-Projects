// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {BoxV1} from "../src/BoxV1.sol";

contract SetNumber is Script {
    address public constant PROXY = 0x425D26125aeD98193A5125FF87E16dA5E7BbFc2e;

    function run() external {
        vm.startBroadcast();
        BoxV1(PROXY).setNumber(100);
        vm.stopBroadcast();
        console.log("Number set to 100");
    }
}