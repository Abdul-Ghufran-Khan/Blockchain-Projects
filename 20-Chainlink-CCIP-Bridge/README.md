![Animated scene](./scene.gif)

# Assignment 20 — Chainlink CCIP Token Bridge

Send test tokens from one chain to another through Chainlink CCIP, trace the source transaction through its CCIP message ID, and check the recipient balance on the destination chain.

*Roman Urdu: Token ek chain se dusri chain CCIP se jata hai. Message ID se usko trace karte hain, phir dusri chain par balance check karte hain.*

## What this project does

- `src/CCIPTokenSender.sol` builds a CCIP message with the receiver and token amount, asks the router for the fee with `getFee`, pays the fee in LINK, approves the router for the token, and calls `ccipSend`. It returns the CCIP **message ID** and emits `MessageSent` with it.
- `src/CCIPTokenReceiver.sol` extends Chainlink `CCIPReceiver`. Only the router can call it. It records the last message ID, source chain, sender, token, and amount, and emits `MessageReceived`.
- Only owner-allowed destination chain selectors can be sent to.

## Run

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge install smartcontractkit/chainlink-brownie-contracts
forge test
```

Tests use a mock router in `test/mocks/` that delivers the token and calls the receiver, so the full send, message ID, fee, and receiver record are checked locally.

## Deploy and send (testnet)

Load `.env` first, then deploy:

```bash
source .env
forge script script/DeployCCIPBridge.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal. The script uses the real Sepolia CCIP router and LINK token.

Real cross-chain send steps:

1. Deploy the receiver on the destination chain with that chain's CCIP router.
2. Deploy the sender on the source chain and allow the destination chain selector with `setAllowedDestination`.
3. Hold a CCIP-supported test token and test LINK on the source chain, approve the sender for both, then call `sendToken`.
4. Take the message ID from the `MessageSent` event and trace it on the CCIP explorer.
5. After delivery, check the recipient token balance on the destination chain.

## Result (theory)

`forge test` result:

```
Ran 4 tests for test/CCIPBridge.t.sol:CCIPBridgeTest
[PASS] testDestinationNotAllowedReverts()
[PASS] testOnlyOwnerCanAllowDestination()
[PASS] testSendTokenThroughCCIP()
[PASS] testZeroAmountReverts()
Suite result: ok. 4 passed; 0 failed; 0 skipped
```

The send test proves: 10 tokens leave the user, 1 LINK fee is paid, the receiver holds 10 tokens, and the receiver records the same message ID, token, and amount.

## When does it revert?

- **Destination not allowed:** sending to a chain selector the owner did not allow reverts.
- **Zero amount or zero receiver:** reverts before calling the router.
- **Not enough LINK or token approval:** the transfer into the sender reverts.

*Roman Urdu: Revert matlab token nahi gaya, message ID bhi nahi bana.*
