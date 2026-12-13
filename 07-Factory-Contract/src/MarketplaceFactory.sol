// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./DynamicToken.sol";
import "./DynamicNFT.sol";
import "./DynamicShop.sol";

contract MarketplaceFactory {
    struct Project {
        address token;
        address nft;
        address shop;
        address creator;
        string tokenName;
        string nftName;
        uint256 price;
    }

    Project[] public projects;

    event ProjectCreated(
        address indexed creator, address token, address nft, address shop, uint256 price
    );

    function createProject(string[] memory names, uint256[] memory numbers)
        public
        returns (address, address, address)
    {
        require(names.length == 4, "Need 4 names");
        require(numbers.length == 4, "Need 4 numbers");
        uint8 decimals = uint8(numbers[0]);
        uint256 price = numbers[3] * 10 ** decimals;
        DynamicToken token = new DynamicToken(names[0], names[1], decimals, numbers[1], msg.sender);
        DynamicNFT nft = new DynamicNFT(names[2], names[3], numbers[2], address(this));
        DynamicShop shop = new DynamicShop(address(token), address(nft), price, msg.sender);
        nft.transferOwnership(address(shop));
        projects.push(
            Project({
                token: address(token),
                nft: address(nft),
                shop: address(shop),
                creator: msg.sender,
                tokenName: names[0],
                nftName: names[2],
                price: price
            })
        );
        emit ProjectCreated(msg.sender, address(token), address(nft), address(shop), price);
        return (address(token), address(nft), address(shop));
    }

    function getProjectsCount() public view returns (uint256) {
        return projects.length;
    }

    function getProject(uint256 index) public view returns (address, address, address, address) {
        Project memory p = projects[index];
        return (p.token, p.nft, p.shop, p.creator);
    }
}
