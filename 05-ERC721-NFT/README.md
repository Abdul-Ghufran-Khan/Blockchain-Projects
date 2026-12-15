![Animated scene](./scene.gif)

# Assignment 05 — ERC-721 NFT

Mint two NFTs with distinct token IDs. Transfer one to another wallet and use ownerOf to show who owns each token afterward.

Collection: AG NFT (AGN), max supply 100, only the owner can mint.

*Roman Urdu: NFT ek unique token hai, har token ka apna ID hota hai. ERC-20 me har token ek jaisa hota hai, NFT me har token alag hota hai.*

## What this contract does

- `DynamicNFT` is an ERC-721 NFT built with OpenZeppelin ERC721 + ERC721URIStorage + Ownable.
- `mint(to, uri)` mints a new NFT. Token IDs start from 1 and increase by 1: first NFT is tokenId 1, second is tokenId 2.
- `ownerOf(tokenId)` tells who owns that token.
- `transferFrom(from, to, tokenId)` moves one NFT to another wallet.
- `tokenURI(tokenId)` gives the off-chain link (JSON) for that NFT.

*Roman Urdu: Mint se naya NFT banta hai. ownerOf se pata chalta hai NFT kis ke pass hai. Transfer se NFT ek wallet se dusre wallet jata hai.*

## Run

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeployNFT.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails.

## Result (theory)

`forge test` result:

```
Ran 4 tests for test/DynamicNFT.t.sol:DynamicNFTTest
[PASS] testMintTwoNFTsWithDistinctIds()
[PASS] testTransferOneNFT()
[PASS] testOnlyOwnerCanMint()
[PASS] testMintBeyondMaxSupplyReverts()
Suite result: ok. 4 passed; 0 failed; 0 skipped
```

What each test proves:

- **Mint two NFTs:** tokenId 1 goes to Alice, tokenId 2 goes to Bob. ownerOf(1) is Alice, ownerOf(2) is Bob.
- **Transfer one NFT:** after owner transfers tokenId 1 to Alice, ownerOf(1) is Alice and ownerOf(2) is still the owner.
- **Only owner can mint:** if Alice tries to mint, it reverts.
- **Mint beyond max supply:** a collection with max supply 2 cannot mint a third NFT, it reverts with "Collection sold out".

## When does it revert?

- **Non-owner mint:** only the owner can mint. Koi aur mint kare to revert.
- **Collection sold out:** totalMinted maxSupply ke barabar ho jaye to agla mint revert hota hai.
- **Non-owner transfer:** jo NFT ka owner nahi hai, wo usko transfer nahi kar sakta, revert hota hai.
- **Wrong tokenId:** jo tokenId mint hi nahi hua, uska ownerOf poochho to revert hota hai.

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi NFT move nahi hota.*
