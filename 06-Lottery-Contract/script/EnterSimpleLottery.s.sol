// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {SimpleLottery} from "../src/SimpleLottery.sol";

contract EnterSimpleLottery is Script {
    function run() external {
        address lottery = 0xc37B45E177A7841EC780b099d3afF2123b528F40;
        vm.startBroadcast();
        SimpleLottery(payable(lottery)).enter{value: 0.01 ether}();
        vm.stopBroadcast();
    }
}
