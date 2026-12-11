// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract LinkToken is ERC20 {
    constructor() ERC20("ChainLink Token", "LINK") {}

    function mint(address to, uint256 value) public {
        _mint(to, value);
    }

    function transferAndCall(address to, uint256 value, bytes calldata data) public returns (bool) {
        _transfer(msg.sender, to, value);
        (bool success, ) = to.call(data);
        return success;
    }
}
