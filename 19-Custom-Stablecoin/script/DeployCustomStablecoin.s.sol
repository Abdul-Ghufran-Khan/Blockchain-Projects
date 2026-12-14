// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import "../src/CustomStableCoin.sol";
import "../src/StablecoinEngineV1.sol";

contract DeployCustomStablecoin is Script {
    address public constant SEPOLIA_WETH = 0xdd13E55209Fd76AfE204dBda4007C227904f0a81;
    address public constant SEPOLIA_ETH_USD_FEED = 0x694AA1769357215DE4FAC081bf1f309aDC325306;

    function run() external returns (address, address) {
        vm.startBroadcast();
        CustomStableCoin stablecoin = new CustomStableCoin();
        StablecoinEngineV1 v1 = new StablecoinEngineV1();
        bytes memory data = abi.encodeWithSignature(
            "initialize(address,address,address,address)",
            SEPOLIA_WETH,
            SEPOLIA_ETH_USD_FEED,
            address(stablecoin),
            msg.sender
        );
        ERC1967Proxy proxy = new ERC1967Proxy(address(v1), data);
        stablecoin.transferOwnership(address(proxy));
        vm.stopBroadcast();
        return (address(stablecoin), address(proxy));
    }
}
