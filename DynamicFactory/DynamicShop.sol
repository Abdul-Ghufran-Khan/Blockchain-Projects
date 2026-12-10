// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

interface IDynamicNFT {
    function mint(address to, string memory uri) external returns (uint256);
}

contract DynamicShop is Ownable {
    IERC20 public token;
    IDynamicNFT public nft;
    uint256 public price;

    event NFTPurchased(address indexed buyer, uint256 indexed tokenId, uint256 price);

    constructor(
        address _token,
        address _nft,
        uint256 _price,
        address _owner
    ) Ownable(_owner) {
        token = IERC20(_token);
        nft = IDynamicNFT(_nft);
        price = _price;
    }

    function buyNFT(string memory uri) public returns (uint256) {
        require(token.transferFrom(msg.sender, address(this), price), "Payment failed");
        uint256 tokenId = nft.mint(msg.sender, uri);
        emit NFTPurchased(msg.sender, tokenId, price);
        return tokenId;
    }

    function withdrawTokens() public onlyOwner {
        uint256 balance = token.balanceOf(address(this));
        require(balance > 0, "No tokens to withdraw");
        require(token.transfer(owner(), balance), "Withdraw failed");
    }
}
