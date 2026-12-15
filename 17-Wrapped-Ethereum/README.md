![Animated scene](./scene.gif)

# Assignment 17 — Wrapped Ethereum (WETH)

ETH is wrapped into an ERC-20 token at 1 to 1. Depositing ETH mints the same amount of WETH, and withdrawing burns WETH and returns the same amount of ETH.

*Roman Urdu: 1 ETH do, 1 WETH milega. WETH wapas karo, wo burn ho jayega aur 1 ETH wapas milega.*

## What this project does

- `src/WETH.sol` is an OpenZeppelin ERC-20 token named Wrapped Ether, symbol WETH, 18 decimals.
- `deposit()` is payable: it mints WETH equal to `msg.value`. Mint happens on deposit.
- `withdraw(amount)` burns that amount of WETH and sends the same amount of ETH back. Burn happens on withdraw.
- Sending ETH directly to the contract also wraps it, through `receive()` and `fallback()`.
- WETH can be transferred and approved like any ERC-20 token. The ETH held by the contract always equals the total WETH supply.

*Roman Urdu: Mint deposit par hota hai, burn withdraw par hota hai. Contract me jitna ETH hai, utna hi WETH bahar hai.*

## Run

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeployWETH.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails.

## Result (theory)

`forge test` result:

```
Ran 6 tests for test/WETH.t.sol:WETHTest
[PASS] testDepositMintsOneToOne()
[PASS] testDepositZeroReverts()
[PASS] testSendETHDirectlyWraps()
[PASS] testTransferWETH()
[PASS] testWithdrawMoreThanBalanceReverts()
[PASS] testWithdrawPartBurnsAndReturnsETH()
Suite result: ok. 6 passed; 0 failed; 0 skipped
```

What each test proves:

- **Deposit mints 1 to 1:** depositing 1 ETH gives 1 WETH, contract holds 1 ETH.
- **Withdraw part:** withdrawing 0.4 from 1 WETH burns 0.4, returns 0.4 ETH, 0.6 WETH remains.
- **Direct send wraps:** sending 2 ETH straight to the contract mints 2 WETH.
- **Transfer:** WETH moves between wallets like a normal ERC-20.
- **Too much withdraw reverts:** withdrawing more WETH than the balance reverts.
- **Zero deposit reverts:** depositing 0 ETH reverts with "Send ETH to wrap".

## When does it revert?

- **Zero deposit:** `deposit` with no ETH reverts with "Send ETH to wrap".
- **Zero withdraw:** `withdraw(0)` reverts with "Amount must be greater than zero".
- **More than balance:** withdrawing more WETH than held reverts when burning.

*Roman Urdu: Revert matlab transaction fail ho jati hai, na ETH jata hai na WETH banta hai.*
