// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {Raffle} from "../src/Raffle.sol";

contract EnterRaffle is Script {
    function run() external {
        address raffle = 0x43F20Aa940eeabD46e4fcCa51CccE37539c26ee8;
        vm.startBroadcast();
        Raffle(payable(raffle)).enterRaffle{value: 0.01 ether}();
        vm.stopBroadcast();
    }
}
