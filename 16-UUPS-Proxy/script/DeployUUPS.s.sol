// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {BoxV1} from "../src/BoxV1.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract DeployUUPS is Script {
    function run() external {
        vm.startBroadcast();
        BoxV1 v1 = new BoxV1();
        bytes memory data = abi.encodeWithSignature("initialize(uint256)", 42);
        ERC1967Proxy proxy = new ERC1967Proxy(address(v1), data);
        vm.stopBroadcast();
        console.log("BoxV1:", address(v1));
        console.log("Proxy:", address(proxy));
    }
}