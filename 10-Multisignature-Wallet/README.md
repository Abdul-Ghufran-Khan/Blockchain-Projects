![Animated scene](./scene.gif)

# Assignment 10 — Multisignature Wallet

A wallet with three owners. Two distinct owners must approve a payment before it can be sent. One approval is not enough, and a completed payment executes only once.

*Roman Urdu: Teen owners wala wallet hai. Payment tab jayegi jab do alag owners approve karen. Ek approval kaafi nahi, aur payment sirf ek dafa jayegi.*

## What this contract does

- The constructor takes the owner addresses and how many confirmations are required (for example 3 owners, 2 confirmations).
- `submitTransaction(to, value, data)` — an owner proposes a payment. It is saved with 0 confirmations.
- `confirmTransaction(txIndex)` — an owner approves the payment. The same owner cannot confirm twice.
- `revokeConfirmation(txIndex)` — an owner can take back their approval before execution.
- `executeTransaction(txIndex)` — sends the payment only when confirmations are at least the required number. After execution it is marked executed, so it cannot run again.
- The wallet can receive ETH through `receive()`.

*Roman Urdu: Pehle payment propose hoti hai, phir owners approve karte hain, phir payment jati hai.*

## Run

```bash
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeployMultiSigWallet.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails.

## Result (theory)

`forge test` result:

```
Ran 7 tests for test/MultiSigWallet.t.sol:MultiSigWalletTest
[PASS] testNonOwnerCannotSubmit()
[PASS] testOneApprovalIsNotEnough()
[PASS] testPaymentExecutesOnlyOnce()
[PASS] testRevokeConfirmation()
[PASS] testSameOwnerCannotConfirmTwice()
[PASS] testThreeOwnersAndTwoConfirmationsRequired()
[PASS] testTwoApprovalsExecutePayment()
Suite result: ok. 7 passed; 0 failed; 0 skipped
```

What each test proves:

- **Three owners, two required:** the wallet has 3 owners and needs 2 confirmations.
- **Non-owner cannot submit:** an outsider proposing a payment reverts.
- **One approval is not enough:** executing after only 1 confirmation reverts.
- **Two approvals execute:** after 2 distinct owners confirm, the recipient receives 1 ETH.
- **Executes only once:** executing the same payment again reverts.
- **No double confirm:** the same owner confirming twice reverts.
- **Revoke works:** an owner can remove their confirmation, count goes back to 0.

## When does it revert?

- **Not owner:** a non-owner submitting, confirming, or executing reverts with `not owner`.
- **Cannot execute:** executing with fewer confirmations than required reverts with `cannot execute tx`.
- **Already executed:** executing a completed payment again reverts with `tx already executed`.
- **Already confirmed:** the same owner confirming twice reverts with `tx already confirmed`.
- **Tx does not exist:** confirming or executing a wrong index reverts with `tx does not exist`.

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi ETH move nahi hota.*
