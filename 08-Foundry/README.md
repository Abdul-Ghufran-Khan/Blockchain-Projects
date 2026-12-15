![Animated scene](./scene.gif)

# Assignment 08 — Foundry Development, Testing, Deployment

Use Foundry to build a contract, test a successful call and a revert call, deploy locally on Anvil, read state with Cast, and run the deployment script on a testnet.

*Roman Urdu: Foundry se contract banao, test karo, apne PC par Anvil me deploy karo, Cast se value parho, phir Sepolia par deploy karo.*

## Contract

`Counter` holds one number. `setNumber(n)` sets it, `increment()` adds 1, and `decrement()` subtracts 1. Decrementing from 0 reverts with `CounterUnderflow()`.

This is different from Assignment 02: 02 is about Solidity itself (SimpleStorage, inheritance, factory), 08 is about the Foundry tools (build, test, Anvil, Cast, deployment script) using a small Counter contract.

## 1. Build

```bash
forge build
```

## 2. Test — successful call and revert call

```bash
forge test
```

The tests check successful `setNumber(42)` and `increment()` calls, the `NumberChanged` event, and a revert call: `decrement()` from 0 reverts with `CounterUnderflow()`.

## 3. Deploy locally on Anvil

Start Anvil in one terminal:

```bash
anvil
```

In a second terminal, deploy with Anvil's first test account:

```bash
forge script script/DeployCounter.s.sol --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast
```

## 4. Read state with Cast

Use the contract address printed by the deploy script:

```bash
cast call <CONTRACT_ADDRESS> "number()(uint256)" --rpc-url http://127.0.0.1:8545
cast send <CONTRACT_ADDRESS> "increment()" --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
cast call <CONTRACT_ADDRESS> "number()(uint256)" --rpc-url http://127.0.0.1:8545
```

The first read returns 0, after `increment()` the read returns 1.

*Roman Urdu: Cast se value parhna free hai, increment karna transaction hai.*

## 5. Deploy on Sepolia testnet

First load the `.env` file, then run the same deployment script on Sepolia:

```bash
source .env
forge script script/DeployCounter.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails.

## Result (theory)

`forge test` result:

```
Ran 4 tests for test/Counter.t.sol:CounterTest
[PASS] testDecrementFromZeroReverts()
[PASS] testIncrement()
[PASS] testIncrementEmitsEvent()
[PASS] testSetNumber()
Suite result: ok. 4 passed; 0 failed; 0 skipped
```

## When does it revert?

- **Decrement from zero:** `decrement()` when the number is 0 reverts with `CounterUnderflow()`, because the number cannot go below 0.

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi value change nahi hoti.*
