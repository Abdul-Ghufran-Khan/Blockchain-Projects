// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {SimpleLottery} from "../src/SimpleLottery.sol";

contract DeploySimpleLottery is Script {
    function run() external returns (SimpleLottery) {
        vm.startBroadcast();
        SimpleLottery lottery = new SimpleLottery();
        vm.stopBroadcast();
        return lottery;
    }
}
 