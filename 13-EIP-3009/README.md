![Animated scene](./scene.gif)

# Assignment 13 — EIP-3009 Transfer With Authorization

The holder signs a transfer (recipient, amount, validity window, and a unique nonce). A second wallet submits it and pays the gas, so the holder pays no gas. The authorization works only once.

*Roman Urdu: Holder sirf sign karta hai, gas doosra wallet deta hai. Ek signature sirf ek dafa chalti hai.*

## What this project does

- `src/MockUSDC3009.sol` is a small USDC-like token (6 decimals) that implements EIP-3009 `transferWithAuthorization` for local tests. It checks the validity window, checks the nonce was not used before, recovers the signer from the EIP-712 signature, and only then moves the tokens.
- `script/TransferWithAuthorization.s.sol` does the same thing on Sepolia with the **real USDC contract**. Account 1 signs 1 USDC to Account 3, and the submitting wallet pays the gas.
- The signed message contains: `from`, `to`, `value`, `validAfter`, `validBefore`, and a unique `nonce`. Changing any of them makes the signature invalid.

*Roman Urdu: Signature me receiver, amount, time aur nonce bandhe hote hain, koi cheez badlo to signature kharab ho jati hai.*

## Run

```bash
forge test
```

## Run on Sepolia

First load the `.env` file, then run the script with the relayer wallet paying gas:

```bash
source .env
forge script script/TransferWithAuthorization.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY_2 --broadcast
```

`source .env` loads the values into the terminal, otherwise they stay empty and the script fails. `PRIVATE_KEY` in `.env` is the holder who signs, the `--private-key` on the command is the second wallet that submits and pays gas.

## Result (theory)

`forge test` result:

```
Ran 5 tests for test/EIP3009.t.sol:EIP3009Test
[PASS] testAuthorizationWorksOnlyOnce()
[PASS] testExpiredAuthorizationReverts()
[PASS] testNotYetValidAuthorizationReverts()
[PASS] testRelayerSubmitsAndRecipientGetsUSDC()
[PASS] testWrongSignerReverts()
Suite result: ok. 5 passed; 0 failed; 0 skipped
```

What each test proves:

- **Relayer submits:** the holder only signed, the relayer submitted, the recipient received 1 USDC.
- **Only once:** using the same authorization and nonce again reverts.
- **Expired:** submitting after `validBefore` reverts.
- **Not yet valid:** submitting before `validAfter` reverts.
- **Wrong signer:** a signature from another key reverts.

On Sepolia this was already done with real USDC: Account 1 signed, Account 2 paid gas, Account 3 received 1 USDC.

## When does it revert?

- **Already used:** the same nonce again reverts with `authorization already used`.
- **Expired:** after the validity window it reverts with `authorization expired`.
- **Not yet valid:** before the validity window it reverts with `authorization not yet valid`.
- **Invalid signature:** a wrong signer or changed amount/recipient reverts with `invalid signature`.
- **Insufficient balance:** if the holder has less than the signed amount, it reverts.

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi USDC move nahi hota.*
