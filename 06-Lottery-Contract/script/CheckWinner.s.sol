// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {Raffle} from "../src/Raffle.sol";

contract CheckWinner is Script {
    function run() external view {
        address raffle = 0x43F20Aa940eeabD46e4fcCa51CccE37539c26ee8;
        address winner = Raffle(payable(raffle)).getRecentWinner();
        console.log("Winner:", winner);
        console.log("Players:", Raffle(payable(raffle)).getNumberOfPlayers());
    }
}
