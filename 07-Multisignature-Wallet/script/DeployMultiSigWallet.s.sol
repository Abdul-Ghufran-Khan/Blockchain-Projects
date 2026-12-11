// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {MultiSigWallet} from "../src/MultiSigWallet.sol";

contract DeployMultiSigWallet is Script {
    address public constant OWNER_1 = 0x48500Ec6139aFE5fB06C9A0050faab7165cD0Beb;
    address public constant OWNER_2 = 0x91c7cb4fD4DeE0140559301081A6d2cC055979AA;
    address public constant OWNER_3 = 0x11D890A52eD86b5eFb8c7BE5ddf4784c157c90F6;
    uint256 public constant NUM_CONFIRMATIONS_REQUIRED = 2;

    function run() external returns (MultiSigWallet) {
        address[] memory owners = new address[](3);
        owners[0] = OWNER_1;
        owners[1] = OWNER_2;
        owners[2] = OWNER_3;

        vm.startBroadcast();
        MultiSigWallet wallet = new MultiSigWallet(owners, NUM_CONFIRMATIONS_REQUIRED);
        vm.stopBroadcast();
        return wallet;
    }
}
