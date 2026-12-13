// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/DynamicToken.sol";
import "../src/DynamicNFT.sol";
import "../src/DynamicShop.sol";

contract DynamicShopTest is Test {
    DynamicToken public token;
    DynamicNFT public nft;
    DynamicShop public shop;
    address public owner = makeAddr("owner");
    address public buyer = makeAddr("buyer");
    uint256 public price = 5 * 10 ** 18;

    function setUp() public {
        token = new DynamicToken("AG Token", "AG", 18, 6000000, owner);
        nft = new DynamicNFT("AG NFT", "AGN", 100, owner);
        shop = new DynamicShop(address(token), address(nft), price, owner);
        vm.prank(owner);
        nft.transferOwnership(address(shop));
        vm.prank(owner);
        token.transfer(buyer, 100 * 10 ** 18);
    }

    function testBuyNFTForFiveTokens() public {
        vm.startPrank(buyer);
        token.approve(address(shop), price);
        uint256 tokenId = shop.buyNFT("https://example.com/1.json");
        vm.stopPrank();
        assertEq(tokenId, 1);
        assertEq(nft.ownerOf(1), buyer);
        assertEq(token.balanceOf(buyer), 95 * 10 ** 18);
        assertEq(token.balanceOf(address(shop)), price);
    }

    function testBuyWithoutApproveReverts() public {
        vm.prank(buyer);
        vm.expectRevert();
        shop.buyNFT("https://example.com/1.json");
    }

    function testBuyTwoNFTs() public {
        vm.startPrank(buyer);
        token.approve(address(shop), 2 * price);
        uint256 id1 = shop.buyNFT("https://example.com/1.json");
        uint256 id2 = shop.buyNFT("https://example.com/2.json");
        vm.stopPrank();
        assertEq(id1, 1);
        assertEq(id2, 2);
        assertEq(token.balanceOf(buyer), 90 * 10 ** 18);
        assertEq(token.balanceOf(address(shop)), 2 * price);
    }

    function testOnlyOwnerCanWithdraw() public {
        vm.startPrank(buyer);
        token.approve(address(shop), price);
        shop.buyNFT("https://example.com/1.json");
        vm.expectRevert();
        shop.withdrawTokens();
        vm.stopPrank();

        uint256 ownerBefore = token.balanceOf(owner);
        vm.prank(owner);
        shop.withdrawTokens();
        assertEq(token.balanceOf(address(shop)), 0);
        assertEq(token.balanceOf(owner), ownerBefore + price);
    }
}
