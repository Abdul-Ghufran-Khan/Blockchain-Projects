// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/Delegatecall.sol";

contract DeployDelegatecall is Script {
    function run() external returns (Logic, DelegatecallCaller) {
        vm.startBroadcast();
        Logic logic = new Logic();
        DelegatecallCaller caller = new DelegatecallCaller(address(logic));
        vm.stopBroadcast();
        return (logic, caller);
    }
}
