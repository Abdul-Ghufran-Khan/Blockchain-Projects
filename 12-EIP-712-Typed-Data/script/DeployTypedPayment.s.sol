// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/TypedPayment.sol";

contract DeployTypedPayment is Script {
    function run() external returns (address) {
        vm.startBroadcast();
        TypedPayment typedPayment = new TypedPayment();
        vm.stopBroadcast();
        return address(typedPayment);
    }
}
