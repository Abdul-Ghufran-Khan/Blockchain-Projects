![Animated scene](./scene.gif)

# Assignment 18 — Collateral-Backed Stablecoin

A dollar-targeting stablecoin backed by collateral, following the Patrick Collins project pattern. Users deposit WETH collateral, its dollar value comes from a Chainlink price feed, and they mint DSC against it. If the price drops and the health factor falls below 1, the position can be liquidated.

*Roman Urdu: Pehle collateral jama karo, phir uski value ke hisab se DSC banao. Price gir jaye aur health factor 1 se neeche ho jaye to liquidation ho sakti hai.*

## What this project does

- `src/DecentralizedStableCoin.sol` is the DSC token. Only the engine owns it, so only the engine can mint and burn.
- `src/DSCEngine.sol` holds collateral and debt records: `depositCollateral`, `mintDsc`, `burnDsc`, `redeemCollateral`, and `liquidate`.
- Collateral value is read from the price feed. In tests a mock feed starts ETH at $2000; on Sepolia the deploy script uses the real Chainlink ETH/USD feed and Sepolia WETH.
- Liquidation threshold is 50%: only half the collateral value counts, so minting needs at least 2x collateral value. Health factor below 1 means liquidation is possible.
- A liquidator covers part of the debt and receives that value in collateral plus a 10% bonus.

*Roman Urdu: 10 WETH $2000 par $20,000 hai. Us par zyada se zyada $10,000 DSC ban sakta hai, kyunke aadhi value hi gini jati hai.*

## Run

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeployDSC.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails. The script deploys DSC and the engine, then transfers DSC ownership to the engine.

## Result (theory)

`forge test` result:

```
Ran 6 tests for test/DSCEngine.t.sol:DSCEngineTest
[PASS] testBurnAndRedeem()
[PASS] testCannotLiquidateHealthyUser()
[PASS] testDepositAndMint()
[PASS] testLiquidationAfterPriceDrop()
[PASS] testMintTooMuchReverts()
[PASS] testPriceDropLowersHealthFactor()
Suite result: ok. 6 passed; 0 failed; 0 skipped
```

What each test proves:

- **Deposit and mint:** 10 WETH at $2000 is $20,000 collateral; minting 100 DSC gives health factor 100.
- **Mint too much reverts:** minting more than half the collateral value reverts with "Health factor too low".
- **Price drop:** ETH falling to $10 drops the health factor to 0.5.
- **Liquidation:** covering 50 DSC debt after the drop gives the liquidator 5.5 WETH, including the 10% bonus.
- **Healthy user is safe:** liquidation reverts while the health factor is fine.
- **Burn and redeem:** burning all DSC lets the user redeem all collateral.

## When does it revert?

- **Health factor too low:** minting or redeeming that would push health factor below 1 reverts.
- **Health factor is fine:** liquidating a healthy position reverts.
- **Zero amount:** deposit, mint, burn, redeem, or liquidate with 0 reverts.

*Roman Urdu: Revert matlab transaction fail ho jati hai, collateral aur DSC waisay ke waisay rehte hain.*
