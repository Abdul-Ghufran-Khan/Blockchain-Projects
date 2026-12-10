// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

interface IGhufranNFT {
    function mint(address to, string memory uri) external returns (uint256);
}

contract TokenToNFT is Ownable {
    IERC20 public token;
    IGhufranNFT public nft;

    uint256 public constant PRICE = 5 * 10 ** 18;

    event NFTPurchased(address indexed buyer, uint256 indexed tokenId, uint256 price);

    constructor(address _token, address _nft) Ownable(msg.sender) {
        token = IERC20(_token);
        nft = IGhufranNFT(_nft);
    }

    function buyNFT(string memory uri) public returns (uint256) {
        require(token.transferFrom(msg.sender, address(this), PRICE), "Payment failed");
        uint256 tokenId = nft.mint(msg.sender, uri);
        emit NFTPurchased(msg.sender, tokenId, PRICE);
        return tokenId;
    }

    function withdrawTokens() public onlyOwner {
        uint256 balance = token.balanceOf(address(this));
        require(balance > 0, "No tokens to withdraw");
        require(token.transfer(owner(), balance), "Withdraw failed");
    }
}
