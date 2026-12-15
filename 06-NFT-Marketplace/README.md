![Animated scene](./scene.gif)

# Assignment 06 — NFT Marketplace

Buy 1 NFT by paying 5 ERC-20 tokens. The buyer first approves 5 AG, then `buyNFT` takes the 5 AG and mints 1 new NFT to the buyer.

Token: AG Token (AG), 6,000,000 supply. NFT: AG NFT (AGN), max supply 100. Price: 5 AG = 1 NFT.

*Roman Urdu: Ye ek dukaan hai. Buyer 5 AG deta hai, dukaan usko 1 naya NFT bana kar de deti hai.*

## What these contracts do

- `DynamicToken` is the ERC-20 token from assignment 04.
- `DynamicNFT` is the ERC-721 NFT from assignment 05. Only its owner can mint.
- `DynamicShop` is the marketplace. It holds the price: 5 AG (`5 * 10 ** 18` smallest units).
- Deploy order: token first, then NFT, then shop. After that, NFT ownership is transferred to the shop — without this step `buyNFT` reverts, because only the NFT owner can mint and the shop must be that owner.
- `buyNFT(uri)`: shop takes 5 AG from the buyer with `transferFrom`, then mints 1 NFT directly to the buyer. Token IDs start from 1.
- `withdrawTokens()`: only the shop owner can take out the AG collected in the shop.

*Roman Urdu: Pehle buyer approve karta hai ke dukaan 5 AG le sakti hai. Phir buyNFT se 5 AG dukaan ke pass jate hain aur NFT buyer ko mil jata hai. Dukaan me jama AG sirf owner nikaal sakta hai.*

## Run

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeployMarketplace.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails. The script deploys token, NFT and shop, and transfers NFT ownership to the shop in the same run.

## Result (theory)

`forge test` result:

```
Ran 4 tests for test/DynamicShop.t.sol:DynamicShopTest
[PASS] testBuyNFTForFiveTokens()
[PASS] testBuyTwoNFTs()
[PASS] testBuyWithoutApproveReverts()
[PASS] testOnlyOwnerCanWithdraw()
Suite result: ok. 4 passed; 0 failed; 0 skipped
```

What each test proves:

- **Buy 1 NFT for 5 tokens:** buyer starts with 100 AG, approves 5 AG, buys tokenId 1. Buyer is left with 95 AG + 1 NFT, shop holds 5 AG.
- **Buy 2 NFTs:** buyer approves 10 AG and buys twice, getting tokenId 1 and tokenId 2, left with 90 AG, shop holds 10 AG.
- **Buy without approve:** if the buyer did not approve first, `buyNFT` reverts and no NFT is minted.
- **Only owner can withdraw:** buyer calling `withdrawTokens` reverts; owner calling it takes the collected 5 AG out and the shop balance becomes 0.

## When does it revert?

- **No approve / not enough balance:** shop cannot take 5 AG with `transferFrom`, so `buyNFT` reverts and no NFT is minted.
- **Shop is not NFT owner:** if NFT ownership was not transferred to the shop, mint reverts — and the whole transaction reverts, so the buyer's 5 AG also stay with the buyer.
- **Collection sold out:** after 100 NFTs, the next buy reverts with "Collection sold out".
- **Non-owner withdraw:** only the shop owner can withdraw; anyone else reverts.
- **Empty shop withdraw:** if the shop holds 0 AG, `withdrawTokens` reverts with "No tokens to withdraw".

*Roman Urdu: Revert matlab poori transaction fail ho jati hai — na AG jata hai, na NFT banta hai.*
