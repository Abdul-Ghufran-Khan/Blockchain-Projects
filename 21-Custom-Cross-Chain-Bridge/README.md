![Animated scene](./scene.gif)

# Assignment 21 — Custom Cross-Chain Bridge

A cross-chain bridge without Chainlink. Tokens are burned on the source chain, an authorized backend relayer confirms the burn, and the same amount is minted on the destination chain. Every transfer ID is processed only once.

*Roman Urdu: Ek chain par token burn hota hai, backend confirm karta hai, dusri chain par utna hi mint ho jata hai. Ek transfer do dafa nahi ho sakta.*

## What this project does

- `src/BridgeToken.sol` is the BTK token. Only the bridge owns it, so only the bridge can mint and burn.
- `src/CustomBridge.sol` is deployed on both chains with that chain's token.
- Source chain: `burnForBridge(destinationChainId, recipient, amount)` burns the caller's tokens and creates a unique **transfer ID** from the chain IDs, sender, recipient, amount, and a nonce. It emits `BridgeBurn` with the transfer ID.
- Backend relayer watches for `BridgeBurn`, waits for confirmation, then calls the destination bridge.
- Destination chain: `mintFromBridge(transferId, recipient, amount)` can only be called by the authorized **relayer**. It marks the transfer ID as processed before minting, so the same transfer can never mint twice.

## Run

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge test
```

## Deploy (each chain)

Load `.env` first, then deploy on the source chain and again on the destination chain with that chain's RPC:

```bash
source .env
forge script script/DeployCustomBridge.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal. The deployer is the relayer; change it with `setRelayer`.

## Result (theory)

`forge test` result:

```
Ran 5 tests for test/CustomBridge.t.sol:CustomBridgeTest
[PASS] testBurnMoreThanBalanceReverts()
[PASS] testBurnOnSourceAndMintOnDestination()
[PASS] testOnlyRelayerCanMint()
[PASS] testSameTransferIdCannotBeProcessedTwice()
[PASS] testZeroAmountReverts()
Suite result: ok. 5 passed; 0 failed; 0 skipped
```

The main test proves: burning 10 BTK on the source leaves the user with 90, the relayer mints 10 BTK to the recipient on the destination, and the transfer ID is marked processed.

## When does it revert?

- **Transfer already processed:** minting the same transfer ID a second time reverts.
- **Only relayer:** anyone other than the authorized backend calling `mintFromBridge` reverts.
- **Burn more than balance / zero amount / zero recipient:** reverts on the source.

*Roman Urdu: Revert matlab dusri chain par token mint nahi hoga.*

## Honest limit

The relayer is trusted. If the relayer key is stolen or the backend confirms a burn that never happened, tokens can be minted without a matching burn. That is the trade-off of a custom bridge compared with Chainlink CCIP in assignment 20.
