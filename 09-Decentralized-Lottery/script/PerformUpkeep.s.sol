// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {USDCLottery} from "../src/USDCLottery.sol";

contract PerformUpkeep is Script {
    address public constant LOTTERY = 0x81Db6BB8E8f04a5835093e1eFBc8091Bb7AAE928;

    function run() external {
        vm.startBroadcast();
        USDCLottery(payable(LOTTERY)).performUpkeep("");
        vm.stopBroadcast();
    }
}
