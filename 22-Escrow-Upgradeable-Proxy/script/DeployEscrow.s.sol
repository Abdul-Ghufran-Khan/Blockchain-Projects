// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import "../src/EscrowV1.sol";

contract DeployEscrow is Script {
    function run() external returns (address) {
        vm.startBroadcast();
        EscrowV1 v1 = new EscrowV1();
        bytes memory data = abi.encodeWithSignature("initialize()");
        ERC1967Proxy proxy = new ERC1967Proxy(address(v1), data);
        vm.stopBroadcast();
        return address(proxy);
    }
}
