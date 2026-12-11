// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/DynamicToken.sol";

contract DeployToken is Script {
    function run() external returns (address) {
        vm.startBroadcast();
        DynamicToken token = new DynamicToken("AG Token", "AG", 18, 6000000, msg.sender);
        vm.stopBroadcast();
        return address(token);
    }
}
