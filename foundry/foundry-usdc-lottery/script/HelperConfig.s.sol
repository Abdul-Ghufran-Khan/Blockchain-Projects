// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {MockUSDC} from "../src/MockUSDC.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {LinkToken} from "../test/mocks/LinkToken.sol";

contract HelperConfig is Script {
    struct NetworkConfig {
        uint256 subscriptionId;
        bytes32 gasLane;
        uint256 automationUpdateInterval;
        uint32 callbackGasLimit;
        address vrfCoordinatorV2_5;
        address link;
        address usdc;
        address account;
    }

    NetworkConfig public activeNetworkConfig;

    uint256 public constant SEPOLIA_SUBSCRIPTION_ID =
        31205757156064008308442132830169251423955621954864368334182246358245275684044;

    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = getSepoliaEthConfig();
        } else {
            activeNetworkConfig = getOrCreateAnvilEthConfig();
        }
    }

    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        return NetworkConfig({
            subscriptionId: SEPOLIA_SUBSCRIPTION_ID,
            gasLane: 0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae,
            automationUpdateInterval: 30,
            callbackGasLimit: 200000,
            vrfCoordinatorV2_5: 0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B,
            link: 0x779877A7B0D9E8603169DdbD7836e478b4624789,
            usdc: 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238,
            account: 0x48500Ec6139aFE5fB06C9A0050faab7165cD0Beb
        });
    }

    function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory) {
        if (activeNetworkConfig.vrfCoordinatorV2_5 != address(0)) {
            return activeNetworkConfig;
        }
        uint96 baseFee = 0.25 ether;
        uint96 gasPriceLink = 1e9;
        int256 weiPerUnitLink = 4e15;

        vm.startBroadcast();
        VRFCoordinatorV2_5Mock vrfCoordinatorMock = new VRFCoordinatorV2_5Mock(baseFee, gasPriceLink, weiPerUnitLink);
        LinkToken link = new LinkToken();
        MockUSDC mockUsdc = new MockUSDC();
        vm.stopBroadcast();

        return NetworkConfig({
            subscriptionId: 0,
            gasLane: 0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae,
            automationUpdateInterval: 30,
            callbackGasLimit: 500000,
            vrfCoordinatorV2_5: address(vrfCoordinatorMock),
            link: address(link),
            usdc: address(mockUsdc),
            account: 0x1804c8AB1F12E6bbf3894d4083f33e07309d1f38
        });
    }

    function getConfig() public view returns (NetworkConfig memory) {
    return activeNetworkConfig;
    }
}
