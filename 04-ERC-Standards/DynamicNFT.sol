// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract DynamicNFT is ERC721, ERC721URIStorage, Ownable {
    uint256 private _nextTokenId = 1;
    uint256 public maxSupply;
    uint256 public totalMinted;

    constructor(
        string memory _name,
        string memory _symbol,
        uint256 _maxSupply,
        address _owner
    ) ERC721(_name, _symbol) Ownable(_owner) {
        maxSupply = _maxSupply;
    }

    function mint(address to, string memory uri) public onlyOwner returns (uint256) {
        require(totalMinted < maxSupply, "Collection sold out");
        uint256 tokenId = _nextTokenId++;
        totalMinted++;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
        return tokenId;
    }

    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
