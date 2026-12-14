// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/SignedMessage.sol";

contract DeploySignedMessage is Script {
    function run() external returns (address) {
        vm.startBroadcast();
        SignedMessage signedMessage = new SignedMessage();
        vm.stopBroadcast();
        return address(signedMessage);
    }
}
