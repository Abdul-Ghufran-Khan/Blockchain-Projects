// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {USDCLottery} from "../src/USDCLottery.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {CreateSubscription, FundSubscription, AddConsumer} from "./Interactions.s.sol";

contract DeployUSDCLottery is Script {
    function run() external returns (USDCLottery, HelperConfig) {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory config = helperConfig.getConfig();

        if (config.subscriptionId == 0) {
            CreateSubscription createSubscription = new CreateSubscription();
            config.subscriptionId = createSubscription.createSubscription(
                config.vrfCoordinatorV2_5, config.account
            );
            FundSubscription fundSubscription = new FundSubscription();
            fundSubscription.fundSubscription(
                config.vrfCoordinatorV2_5,
                config.subscriptionId,
                config.link,
                config.account
            );
        }

        vm.startBroadcast(config.account);
        USDCLottery lottery = new USDCLottery(
            config.subscriptionId,
            config.gasLane,
            config.automationUpdateInterval,
            config.callbackGasLimit,
            config.vrfCoordinatorV2_5,
            config.usdc
        );
        vm.stopBroadcast();

        AddConsumer addConsumer = new AddConsumer();
        addConsumer.addConsumer(
            address(lottery),
            config.vrfCoordinatorV2_5,
            config.subscriptionId,
            config.account
        );

        return (lottery, helperConfig);
    }
}
