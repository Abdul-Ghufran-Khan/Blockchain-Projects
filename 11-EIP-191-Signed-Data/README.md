![Animated scene](./scene.gif)

# Assignment 11 — EIP-191 Signed Data

A plain-text message is signed in a wallet, and the contract verifies it by recovering the signer address. If even one word of the message changes, the recovered signer no longer matches the expected signer.

*Roman Urdu: Message par wallet ka signature lagta hai. Contract signature se pata lagata hai ke sign kis ne kiya. Ek word badlo to signature match nahi karta.*

## What this project does

- `src/SignedMessage.sol` hashes the message with `getMessageHash`.
- `getEthSignedMessageHash` adds the EIP-191 prefix `\x19Ethereum Signed Message:\n32`, the same prefix wallets like MetaMask add when signing a plain message. This keeps a signed message from being reused as a transaction.
- `recoverSigner(message, signature)` splits the signature into `r`, `s`, `v` and uses `ecrecover` to get the signer's address.
- `verify(message, signature, expectedSigner)` returns true only when the recovered signer equals the expected signer.

*Roman Urdu: EIP-191 wallet wala tareeqa hai plain message sign karne ka. Contract ulta hisaab karke signer ka address nikaal leta hai.*

## Run

```bash
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeploySignedMessage.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails.

## Result (theory)

`forge test` result:

```
Ran 4 tests for test/SignedMessage.t.sol:SignedMessageTest
[PASS] testChangedWordFails()
[PASS] testInvalidSignatureLengthReverts()
[PASS] testVerifyCorrectSignature()
[PASS] testWrongExpectedSignerFails()
Suite result: ok. 4 passed; 0 failed; 0 skipped
```

What each test proves:

- **Correct signature:** "Hello Blockchain" signed by the signer verifies true, and the recovered address is the signer.
- **Changed word:** the same signature checked against "Hello Blockchains" verifies false.
- **Wrong expected signer:** a valid signature checked against another address verifies false.
- **Bad signature:** a signature that is not 65 bytes reverts.

## When does it revert?

- **Invalid signature length:** a signature that is not exactly 65 bytes reverts with "Invalid signature length".
- A changed message or wrong signer does not revert; `verify` simply returns false.

*Roman Urdu: Message badla to jawab false aata hai, transaction fail nahi hoti.*
