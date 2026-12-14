// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./StablecoinEngineV1.sol";

contract StablecoinEngineV2 is StablecoinEngineV1 {
    function mintFee() public pure override returns (uint256) {
        return 1 ether;
    }

    function version() public pure override returns (uint256) {
        return 2;
    }
}