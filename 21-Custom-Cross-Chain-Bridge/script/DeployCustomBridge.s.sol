// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/BridgeToken.sol";
import "../src/CustomBridge.sol";

contract DeployCustomBridge is Script {
    function run() external returns (address, address) {
        vm.startBroadcast();
        BridgeToken token = new BridgeToken();
        CustomBridge bridge = new CustomBridge(address(token), msg.sender);
        token.transferOwnership(address(bridge));
        vm.stopBroadcast();
        return (address(token), address(bridge));
    }
}
