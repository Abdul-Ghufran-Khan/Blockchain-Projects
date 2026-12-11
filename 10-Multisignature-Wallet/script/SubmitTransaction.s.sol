// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {MultiSigWallet} from "../src/MultiSigWallet.sol";

contract SubmitTransaction is Script {
    address public constant WALLET = 0x803704C3bd871d6534C084A0E9881CE21A0D1202;
    address public constant TO = 0x11D890A52eD86b5eFb8c7BE5ddf4784c157c90F6;
    uint256 public constant VALUE = 0.01 ether;

    function run() external {
        vm.startBroadcast();
        MultiSigWallet(payable(WALLET)).submitTransaction(TO, VALUE, "");
        vm.stopBroadcast();
    }
}
