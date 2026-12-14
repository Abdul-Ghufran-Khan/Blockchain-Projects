// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/CCIPTokenSender.sol";
import "../src/CCIPTokenReceiver.sol";

contract DeployCCIPBridge is Script {
    address public constant SEPOLIA_CCIP_ROUTER = 0x0BF3dE8c5D3e8A2B34D2BEeB17ABfCeBaf363A59;
    address public constant SEPOLIA_LINK = 0x779877A7B0D9E8603169DdbD7836e478b4624789;

    function run() external returns (address, address) {
        vm.startBroadcast();
        CCIPTokenSender sender = new CCIPTokenSender(SEPOLIA_CCIP_ROUTER, SEPOLIA_LINK);
        CCIPTokenReceiver receiver = new CCIPTokenReceiver(SEPOLIA_CCIP_ROUTER);
        vm.stopBroadcast();
        return (address(sender), address(receiver));
    }
}
