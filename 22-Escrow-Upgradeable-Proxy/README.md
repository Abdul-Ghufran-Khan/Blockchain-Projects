![Animated scene](./scene.gif)

# Assignment 22 — Escrow Smart Contract Using Upgradeable Proxy

**Name:** Abdul Ghufran
**Student ID:** 15709

An escrow system where the buyer's funds stay locked in the contract until the agreed work is done. The seller receives the funds on release, the buyer is refunded if needed, and an arbitrator resolves disputes. The contract runs behind a UUPS upgradeable proxy and is upgraded from V1 to V2.

*Roman Urdu: Buyer ke paisay contract me band rehte hain. Kaam pura ho to seller ko milte hain, jhagra ho to arbitrator faisla karta hai, warna buyer ko refund mil jata hai.*

## Roles

- **Buyer** creates the escrow, deposits funds, releases funds, raises dispute, and can refund before seller acceptance.
- **Seller** accepts the escrow, raises dispute, and receives funds on release.
- **Arbitrator** resolves a dispute by releasing funds to the seller or refunding the buyer.

## How it works

1. `createEscrow(seller, arbitrator, amount)` — buyer creates an escrow.
2. `depositFunds(id)` — buyer deposits the exact amount.
3. `acceptEscrow(id)` — seller accepts.
4. `releaseFunds(id)` — buyer releases funds to the seller.
5. `raiseDispute(id)` — buyer or seller raises a dispute.
6. `resolveDispute(id, releaseToSeller)` — arbitrator decides.
7. `refundBuyer(id)` — buyer refunds before seller acceptance.

States: Created, Funded, Accepted, Released, Disputed, Refunded.

## Upgrade

`src/EscrowV1.sol` is deployed behind an ERC1967 UUPS proxy. `src/EscrowV2.sol` adds `version()` returning 2 and `getEscrowCount()`. Upgrading keeps the same proxy address, escrow data, and locked funds.

## Run

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge install OpenZeppelin/openzeppelin-contracts-upgradeable
forge test
```

## Deploy (Sepolia)

Load `.env` first, then deploy the proxy:

```bash
source .env
forge script script/DeployEscrow.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal. Take screenshots of the deployment and transactions for submission.

To upgrade, put the proxy address in `script/UpgradeEscrow.s.sol`, then run it the same way with `source .env` first.

JavaScript demo after deployment:

```bash
npm install ethers dotenv
node script/escrow-demo.js
```

It reads SEPOLIA_RPC_URL, PRIVATE_KEY, CONTRACT_ADDRESS, SELLER, and ARBITRATOR from `.env`. Never commit `.env`.

## Result (theory)

`forge test` result:

```
Ran 8 tests for test/Escrow.t.sol:EscrowTest
[PASS] testAcceptAndReleaseToSeller()
[PASS] testCreateAndDeposit()
[PASS] testDisputeResolvedToBuyer()
[PASS] testDisputeResolvedToSeller()
[PASS] testOnlyArbitratorCanResolve()
[PASS] testRefundBuyerBeforeAcceptance()
[PASS] testUpgradeToV2KeepsProxyAndEscrow()
[PASS] testWrongDepositAmountReverts()
Suite result: ok. 8 passed; 0 failed; 0 skipped
```

## When does it revert?

- **Wrong deposit amount:** deposit must equal the escrow amount.
- **Only buyer / seller / arbitrator:** each action checks the caller's role.
- **Wrong state:** for example, release before acceptance or refund after acceptance reverts.

*Roman Urdu: Revert matlab paisay nahi jayenge, escrow waisa hi rahega.*
