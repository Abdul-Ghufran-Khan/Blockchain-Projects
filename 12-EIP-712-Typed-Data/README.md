![Animated scene](./scene.gif)

# Assignment 12 — EIP-712 Typed Structured Data

A payment message with a recipient and an amount is signed with a domain that identifies the chain and the verifying contract. The contract verifies the signature on-chain by recovering the signer.

*Roman Urdu: EIP-712 me message saaf likha hota hai, kis ko kitna dena hai. Domain batata hai ye signature kis chain aur kis contract ke liye hai, doosri jagah nahi chalega.*

## What this project does

- `src/TypedPayment.sol` defines the domain: name `TypedPayment`, version `1`, `block.chainid`, and `address(this)` as the verifying contract.
- The signed struct is `Payment(address recipient,uint256 amount)`.
- `hashPayment(recipient, amount)` builds the EIP-712 digest: `\x19\x01` + domain separator + struct hash.
- `verify(recipient, amount, signature, expectedSigner)` recovers the signer with `ecrecover` and compares it with the expected signer.
- `script/sign-payment.js` is the JavaScript demo: ethers `signTypedData` signs the payment in the wallet, then calls `verify` on the deployed contract.

*Roman Urdu: Sign JS/wallet me hota hai, check contract karta hai. Amount ya recipient badlo to signature match nahi karta.*

## Run

```bash
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeployTypedPayment.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails.

Then sign and verify with JavaScript. Put `CONTRACT_ADDRESS` in `.env` as well:

```bash
npm install ethers dotenv
node script/sign-payment.js
```

## Result (theory)

`forge test` result:

```
Ran 5 tests for test/TypedPayment.t.sol:TypedPaymentTest
[PASS] testChangedAmountFails()
[PASS] testChangedRecipientFails()
[PASS] testInvalidSignatureLengthReverts()
[PASS] testVerifyCorrectPayment()
[PASS] testWrongExpectedSignerFails()
Suite result: ok. 5 passed; 0 failed; 0 skipped
```

What each test proves:

- **Correct payment:** recipient + amount 100 signed by the signer verifies true.
- **Changed amount:** the same signature checked with amount 200 verifies false.
- **Changed recipient:** the same signature checked with another recipient verifies false.
- **Wrong expected signer:** a valid signature checked against another address verifies false.
- **Bad signature:** a signature that is not 65 bytes reverts.

## When does it revert?

- **Invalid signature length:** a signature that is not exactly 65 bytes reverts with "Invalid signature length".
- A changed amount, recipient, or wrong signer does not revert; `verify` simply returns false.

*Roman Urdu: Data badla to jawab false aata hai, transaction fail nahi hoti.*
