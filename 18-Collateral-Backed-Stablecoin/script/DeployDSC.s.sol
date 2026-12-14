// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/DecentralizedStableCoin.sol";
import "../src/DSCEngine.sol";

contract DeployDSC is Script {
    address public constant SEPOLIA_WETH = 0xdd13E55209Fd76AfE204dBda4007C227904f0a81;
    address public constant SEPOLIA_ETH_USD_FEED = 0x694AA1769357215DE4FAC081bf1f309aDC325306;

    function run() external returns (address, address) {
        vm.startBroadcast();
        DecentralizedStableCoin dsc = new DecentralizedStableCoin();
        DSCEngine engine = new DSCEngine(SEPOLIA_WETH, SEPOLIA_ETH_USD_FEED, address(dsc));
        dsc.transferOwnership(address(engine));
        vm.stopBroadcast();
        return (address(dsc), address(engine));
    }
}
