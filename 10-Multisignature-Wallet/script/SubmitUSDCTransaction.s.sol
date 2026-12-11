// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {MultiSigWallet} from "../src/MultiSigWallet.sol";

contract SubmitUSDCTransaction is Script {
    address public constant WALLET = 0x803704C3bd871d6534C084A0E9881CE21A0D1202;
    address public constant USDC = 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238;
    address public constant TO = 0x11D890A52eD86b5eFb8c7BE5ddf4784c157c90F6;
    uint256 public constant AMOUNT = 4_000_000;

    function run() external {
        bytes memory data = abi.encodeWithSignature("transfer(address,uint256)", TO, AMOUNT);
        vm.startBroadcast();
        MultiSigWallet(payable(WALLET)).submitTransaction(USDC, 0, data);
        vm.stopBroadcast();
    }
}
