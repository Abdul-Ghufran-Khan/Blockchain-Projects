// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MarketplaceFactory.sol";
import "../src/DynamicToken.sol";
import "../src/DynamicNFT.sol";
import "../src/DynamicShop.sol";

contract MarketplaceFactoryTest is Test {
    MarketplaceFactory public factory;
    address public creator = makeAddr("creator");
    address public buyer = makeAddr("buyer");

    function setUp() public {
        factory = new MarketplaceFactory();
    }

    function _names() internal pure returns (string[] memory names) {
        names = new string[](4);
        names[0] = "AG Token";
        names[1] = "AG";
        names[2] = "AG NFT";
        names[3] = "AGN";
    }

    function _numbers() internal pure returns (uint256[] memory numbers) {
        numbers = new uint256[](4);
        numbers[0] = 18;
        numbers[1] = 6000000;
        numbers[2] = 100;
        numbers[3] = 5;
    }

    function testCreateProjectDeploysAllThree() public {
        vm.prank(creator);
        (address token, address nft, address shop) =
            factory.createProject(_names(), _numbers());
        assertTrue(token != address(0));
        assertTrue(nft != address(0));
        assertTrue(shop != address(0));
        assertEq(factory.getProjectsCount(), 1);
        (address t, address n, address s, address c) = factory.getProject(0);
        assertEq(t, token);
        assertEq(n, nft);
        assertEq(s, shop);
        assertEq(c, creator);
        assertEq(DynamicToken(token).balanceOf(creator), 6000000 * 10 ** 18);
        assertEq(DynamicNFT(nft).owner(), shop);
        assertEq(DynamicShop(shop).price(), 5 * 10 ** 18);
    }

    function testCreatedShopSellsNFT() public {
        vm.prank(creator);
        (address token, address nft, address shop) =
            factory.createProject(_names(), _numbers());
        vm.prank(creator);
        DynamicToken(token).transfer(buyer, 100 * 10 ** 18);
        vm.startPrank(buyer);
        DynamicToken(token).approve(shop, 5 * 10 ** 18);
        uint256 tokenId = DynamicShop(shop).buyNFT("https://example.com/1.json");
        vm.stopPrank();
        assertEq(tokenId, 1);
        assertEq(DynamicNFT(nft).ownerOf(1), buyer);
        assertEq(DynamicToken(token).balanceOf(buyer), 95 * 10 ** 18);
    }

    function testCreateTwoProjects() public {
        vm.startPrank(creator);
        factory.createProject(_names(), _numbers());
        factory.createProject(_names(), _numbers());
        vm.stopPrank();
        assertEq(factory.getProjectsCount(), 2);
    }

    function testWrongNamesReverts() public {
        string[] memory names = new string[](2);
        names[0] = "AG Token";
        names[1] = "AG";
        vm.expectRevert("Need 4 names");
        factory.createProject(names, _numbers());
    }
}
