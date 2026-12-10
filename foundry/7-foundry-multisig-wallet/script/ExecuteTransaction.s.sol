// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {MultiSigWallet} from "../src/MultiSigWallet.sol";

contract ExecuteTransaction is Script {
    address public constant WALLET = 0x803704C3bd871d6534C084A0E9881CE21A0D1202;
    uint256 public constant TX_INDEX = 1;

    function run() external {
        vm.startBroadcast();
        MultiSigWallet(payable(WALLET)).executeTransaction(TX_INDEX);
        vm.stopBroadcast();
    }
}


