// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./DynamicNFT.sol";

contract DynamicShop is Ownable {
    IERC20 public token;
    DynamicNFT public nft;
    uint256 public price;

    event NFTBought(address indexed buyer, uint256 indexed tokenId, uint256 pricePaid);
    event TokensWithdrawn(address indexed to, uint256 amount);

    constructor(address _token, address _nft, uint256 _price, address _owner) Ownable(_owner) {
        token = IERC20(_token);
        nft = DynamicNFT(_nft);
        price = _price;
    }

    function buyNFT(string memory uri) public returns (uint256) {
        require(token.transferFrom(msg.sender, address(this), price), "Token transfer failed");
        uint256 tokenId = nft.mint(msg.sender, uri);
        emit NFTBought(msg.sender, tokenId, price);
        return tokenId;
    }

    function withdrawTokens() public onlyOwner {
        uint256 amount = token.balanceOf(address(this));
        require(amount > 0, "No tokens to withdraw");
        require(token.transfer(owner(), amount), "Token transfer failed");
        emit TokensWithdrawn(owner(), amount);
    }
}
