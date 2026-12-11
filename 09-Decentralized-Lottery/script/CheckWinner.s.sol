// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {USDCLottery} from "../src/USDCLottery.sol";

contract CheckWinner is Script {
    address public constant LOTTERY = 0x81Db6BB8E8f04a5835093e1eFBc8091Bb7AAE928;

    function run() external view {
        address winner = USDCLottery(payable(LOTTERY)).getRecentWinner();
        uint256 players = USDCLottery(payable(LOTTERY)).getNumberOfPlayers();
        uint256 pot = USDCLottery(payable(LOTTERY)).getTotalPot();
        console.log("Winner:", winner);
        console.log("Players:", players);
        console.log("TotalPot USDC units:", pot);
    }
}
