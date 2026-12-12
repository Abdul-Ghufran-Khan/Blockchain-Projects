# Assignment 08 — Foundry Development, Testing, Deployment

Use Foundry to build a contract, test a successful call and a revert call, deploy locally on Anvil, read state with Cast, and run the deployment script on a testnet.

*Roman Urdu: Foundry se contract banao, test karo, apne PC par Anvil me deploy karo, Cast se value parho, phir Sepolia par deploy karo.*

## Contract

`SimpleStorage` stores a favorite number with `store(number)` and reads it with `retrieve()`. Storing 0 reverts with `InvalidNumber()`. `addPerson(name, number)` saves a person in a list and a mapping.

## 1. Build

```bash
forge build
```

## 2. Test — successful call and revert call

```bash
forge test
```

The tests check a successful `store(42)` / `retrieve()`, the `ValueUpdated` event, `addPerson()`, and a revert call: `store(0)` reverts with `InvalidNumber()`.

## 3. Deploy locally on Anvil

Start Anvil in one terminal:

```bash
anvil
```

In a second terminal, deploy with Anvil's first test account:

```bash
forge script script/DeploySimpleStorage.s.sol --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast
```

## 4. Read state with Cast

Use the contract address printed by the deploy script:

```bash
cast call <CONTRACT_ADDRESS> "retrieve()(uint256)" --rpc-url http://127.0.0.1:8545
cast send <CONTRACT_ADDRESS> "store(uint256)" 42 --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
cast call <CONTRACT_ADDRESS> "retrieve()(uint256)" --rpc-url http://127.0.0.1:8545
```

The first read returns 0, after `store(42)` the read returns 42.

*Roman Urdu: Cast se value parhna free hai, store karna transaction hai.*

## 5. Deploy on Sepolia testnet

First load the `.env` file, then run the same deployment script on Sepolia:

```bash
source .env
forge script script/DeploySimpleStorage.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails.

## Result (theory)

`forge test` result:

```
Ran 4 tests for test/SimpleStorage.t.sol:SimpleStorageTest
[PASS] testAddPerson()
[PASS] testStoreAndRetrieve()
[PASS] testStoreEmitsEvent()
[PASS] testStoreZeroReverts()
Suite result: ok. 4 passed; 0 failed; 0 skipped
```

## When does it revert?

- **Storing zero:** `store(0)` reverts with `InvalidNumber()`, because the favorite number cannot be 0.

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi value change nahi hoti.*
