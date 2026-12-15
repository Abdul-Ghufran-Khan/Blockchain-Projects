![Animated scene](./scene.gif)

# Assignment 19 — Custom Stablecoin with Mint Fee and UUPS Upgrade

A collateral-backed stablecoin whose engine starts as V1 with fee-free minting. A borrower opens a position, then the engine is upgraded through a UUPS proxy to V2, which charges a flat $1 fee on every successful mint, paid to the treasury. The proxy address, collateral, and debt stay the same across the upgrade.

*Roman Urdu: Pehle V1 me fee nahi hai. Upgrade ke baad V2 me har mint par $1 fee treasury ko jati hai. Address, collateral aur debt waisay rehte hain.*

## What this project does

- `src/CustomStableCoin.sol` is the CSC token. Only the engine proxy owns it.
- `src/StablecoinEngineV1.sol` is the UUPS engine: deposit WETH collateral, mint CSC against its dollar value from the price feed, burn, and redeem. `mintFee()` returns 0 and `version()` returns 1.
- `src/StablecoinEngineV2.sol` extends V1 and changes only two things: `mintFee()` returns 1 CSC ($1) and `version()` returns 2. Storage layout is unchanged.
- On a V2 mint, the user receives the amount asked for, the treasury receives 1 CSC fee, and the user's debt increases by amount + fee.
- Health factor uses the 50% liquidation threshold from assignment 18: minting needs at least 2x collateral value.

*Roman Urdu: 50 CSC mint karo to 50 tumhe milte hain, 1 treasury ko jata hai, debt 51 ho jata hai.*

## Run

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge install OpenZeppelin/openzeppelin-contracts-upgradeable
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy V1 behind the proxy:

```bash
source .env
forge script script/DeployCustomStablecoin.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails. The deployer is the treasury.

To upgrade later, put the proxy address in `script/UpgradeToV2.s.sol`, then run it the same way with `source .env` first.

## Result (theory)

`forge test` result:

```
Ran 5 tests for test/CustomStablecoin.t.sol:CustomStablecoinTest
[PASS] testMintTooMuchReverts()
[PASS] testNonOwnerCannotUpgrade()
[PASS] testUpgradeKeepsProxyCollateralAndDebt()
[PASS] testV1MintHasNoFee()
[PASS] testV2MintChargesOneDollarFeeToTreasury()
Suite result: ok. 5 passed; 0 failed; 0 skipped
```

What each test proves:

- **V1 no fee:** depositing 10 WETH and minting 100 CSC gives the user 100, treasury 0, debt 100.
- **Upgrade preserves state:** after upgrading to V2, proxy address is the same, collateral is still 10 WETH, debt is still 100.
- **V2 fee:** minting 50 more gives the user 50, treasury 1, and debt becomes 151.
- **Only owner upgrades:** a non-owner upgrade reverts.
- **Mint too much reverts:** minting beyond half the collateral value reverts.

## When does it revert?

- **Health factor too low:** minting or redeeming that would push health factor below 1 reverts.
- **Non-owner upgrade:** upgrading from another wallet reverts.
- **Zero amount:** deposit, mint, burn, or redeem with 0 reverts.

*Roman Urdu: Revert matlab transaction fail ho jati hai, collateral, debt aur fee kuch nahi badalta.*
