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
        address indexed creator,
        address token,
        address nft,
        address shop,
        uint256 price
    );

    function createProject(
        string[] memory names,
        uint256[] memory numbers
    ) public returns (address token, address nft, address shop) {
        require(names.length == 4, "Need 4 names");
        require(numbers.length == 4, "Need 4 numbers");

        // names[0] = token name, names[1] = token symbol
        // names[2] = NFT name,    names[3] = NFT symbol
        // numbers[0] = decimals,  numbers[1] = token supply (whole tokens)
        // numbers[2] = NFT max supply, numbers[3] = price in whole tokens
        uint8 decimalsValue = uint8(numbers[0]);
        uint256 price = numbers[3] * 10 ** decimalsValue;

        token = address(
            new DynamicToken(names[0], names[1], decimalsValue, numbers[1], msg.sender)
        );
        nft = address(
            new DynamicNFT(names[2], names[3], numbers[2], address(this))
        );
        shop = address(new DynamicShop(token, nft, price, msg.sender));

        DynamicNFT(nft).transferOwnership(shop);

        projects.push(
            Project(token, nft, shop, msg.sender, names[0], names[2], price)
        );

        emit ProjectCreated(msg.sender, token, nft, shop, price);
        return (token, nft, shop);
    }

    function getProjectsCount() public view returns (uint256) {
        return projects.length;
    }

    function getProject(
        uint256 index
    )
        public
        view
        returns (address token, address nft, address shop, address creator)
    {
        Project storage p = projects[index];
        return (p.token, p.nft, p.shop, p.creator);
    }
}
