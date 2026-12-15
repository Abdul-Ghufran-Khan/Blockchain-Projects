// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/EscrowV1.sol";
import "../src/EscrowV2.sol";

contract UpgradeEscrow is Script {
    address public constant PROXY = address(0);

    function run() external returns (address) {
        require(PROXY != address(0), "Set PROXY address first");
        vm.startBroadcast();
        EscrowV2 v2 = new EscrowV2();
        EscrowV1(PROXY).upgradeToAndCall(address(v2), "");
        vm.stopBroadcast();
        return address(v2);
    }
}
