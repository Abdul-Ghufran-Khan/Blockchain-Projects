![Animated scene](./scene.gif)

# Assignment 07 — Factory Contract

One factory call deploys a new ERC-20 token, a new NFT collection, and a new marketplace in a single transaction. The factory records all three addresses so the creator can find the project later.

*Roman Urdu: Factory ek machine hai. Ek dafa chalao, token, NFT aur dukaan teeno ban jate hain, aur unke address bhi likh liye jate hain.*

## What this project does

- `src/MarketplaceFactory.sol` is the factory. `createProject(names, numbers)` deploys everything in one transaction.
- `names` = token name, token symbol, NFT name, NFT symbol. Example: `["AG Token", "AG", "AG NFT", "AGN"]`.
- `numbers` = token decimals, token supply in whole tokens, NFT max supply, NFT price in whole tokens. Example: `[18, 6000000, 100, 5]`.
- The token supply goes to the creator. The shop owner is the creator. NFT ownership is transferred to the shop automatically, so the shop can mint when someone buys.
- Every project is saved in the `projects` list with token, NFT, shop, creator, names, and price. `getProjectsCount()` and `getProject(index)` read it back.
- `ProjectCreated` event is emitted with the creator and all three addresses.

*Roman Urdu: Creator ko sirf naam aur number dene hain. Baaki deploy aur setting factory khud kar deti hai.*

## Run

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeployFactory.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails. After deploying the factory, call `createProject` on it to create a full project.

## Result (theory)

`forge test` result:

```
Ran 4 tests for test/MarketplaceFactory.t.sol:MarketplaceFactoryTest
[PASS] testCreateProjectDeploysAllThree()
[PASS] testCreateTwoProjects()
[PASS] testCreatedShopSellsNFT()
[PASS] testWrongNamesReverts()
Suite result: ok. 4 passed; 0 failed; 0 skipped
```

What each test proves:

- **All three deploy:** one `createProject` call returns token, NFT, and shop addresses, the project is recorded, creator holds the full token supply, shop owns the NFT contract, and price is 5 AG.
- **Created shop works:** a buyer pays 5 AG to the factory-made shop and receives NFT tokenId 1.
- **Two projects:** calling `createProject` twice records 2 projects.
- **Wrong input reverts:** giving fewer than 4 names reverts with "Need 4 names".

## When does it revert?

- **Wrong names count:** fewer or more than 4 names reverts with "Need 4 names".
- **Wrong numbers count:** fewer or more than 4 numbers reverts with "Need 4 numbers".
- **Bad project index:** `getProject` with an index that does not exist reverts.

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi contract deploy nahi hota.*
