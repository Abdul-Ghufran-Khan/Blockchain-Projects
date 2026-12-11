// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract DynamicToken is ERC20, Ownable {
    uint8 private _customDecimals;

    constructor(
        string memory _name,
        string memory _symbol,
        uint8 _decimals,
        uint256 _totalSupply,
        address _owner
    ) ERC20(_name, _symbol) Ownable(_owner) {
        _customDecimals = _decimals;
        _mint(_owner, _totalSupply * 10 ** _decimals);
    }

    function decimals() public view override returns (uint8) {
        return _customDecimals;
    }
}
