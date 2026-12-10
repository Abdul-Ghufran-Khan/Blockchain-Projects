// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";

interface IERC20Approve {
    function approve(address spender, uint256 amount) external returns (bool);
}

contract ApproveUSDC is Script {
    address public constant LOTTERY = 0x81Db6BB8E8f04a5835093e1eFBc8091Bb7AAE928;
    address public constant USDC = 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238;
    uint256 public constant AMOUNT = 4_000_000;

    function run() external {
        vm.startBroadcast();
        IERC20Approve(USDC).approve(LOTTERY, AMOUNT);
        vm.stopBroadcast();
    }
}
