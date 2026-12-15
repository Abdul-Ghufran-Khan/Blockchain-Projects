// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./EscrowV1.sol";

contract EscrowV2 is EscrowV1 {
    function version() public pure override returns (uint256) {
        return 2;
    }

    function getEscrowCount() external view returns (uint256) {
        return escrowCount;
    }
}
