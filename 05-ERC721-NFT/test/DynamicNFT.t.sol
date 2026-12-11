// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/DynamicNFT.sol";

contract DynamicNFTTest is Test {
    DynamicNFT public nft;
    address public owner = makeAddr("owner");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    function setUp() public {
        nft = new DynamicNFT("AG NFT", "AGN", 100, owner);
    }

    function testMintTwoNFTsWithDistinctIds() public {
        vm.prank(owner);
        uint256 id1 = nft.mint(alice, "https://example.com/1.json");
        vm.prank(owner);
        uint256 id2 = nft.mint(bob, "https://example.com/2.json");
        assertEq(id1, 1);
        assertEq(id2, 2);
        assertEq(nft.ownerOf(1), alice);
        assertEq(nft.ownerOf(2), bob);
        assertEq(nft.totalMinted(), 2);
    }

    function testTransferOneNFT() public {
        vm.prank(owner);
        nft.mint(owner, "https://example.com/1.json");
        vm.prank(owner);
        nft.mint(owner, "https://example.com/2.json");

        vm.prank(owner);
        nft.transferFrom(owner, alice, 1);

        assertEq(nft.ownerOf(1), alice);
        assertEq(nft.ownerOf(2), owner);
    }

    function testOnlyOwnerCanMint() public {
        vm.prank(alice);
        vm.expectRevert();
        nft.mint(alice, "https://example.com/1.json");
    }

    function testMintBeyondMaxSupplyReverts() public {
        DynamicNFT small = new DynamicNFT("AG NFT", "AGN", 2, owner);
        vm.prank(owner);
        small.mint(alice, "https://example.com/1.json");
        vm.prank(owner);
        small.mint(bob, "https://example.com/2.json");
        vm.prank(owner);
        vm.expectRevert("Collection sold out");
        small.mint(alice, "https://example.com/3.json");
    }
}
