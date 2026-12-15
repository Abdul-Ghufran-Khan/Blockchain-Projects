![Animated scene](./scene.gif)

# Assignment 03 — Fund Me Contract

Accepts ETH contributions, records each address that contributed, and only the owner can withdraw.

*Roman Urdu: Log ETH bhejte hain, contract har bande ka address aur amount save karta hai. Paisay sirf owner nikaal sakta hai.*

## What this contract does

- `fund()` accepts ETH. The ETH must be worth at least **$5**, checked with a Chainlink ETH/USD price feed through `PriceConverter`.
- Every contribution is recorded in `addressToAmountFunded` and the sender is added to the `funders` list.
- `withdraw()` can only be called by the owner. It clears every funder's recorded amount and sends the whole contract balance to the owner.
- Sending ETH directly to the contract also works: `receive()` and `fallback()` both call `fund()`.

*Roman Urdu: Kam se kam 5 dollar ke barabar ETH bhejna parega. Us se kam bhejo ge to transaction fail ho jayegi.*

## Price feed

On Sepolia the deploy script uses the Chainlink ETH/USD feed at `0x694AA1769357215DE4FAC081bf1f309aDC325306`. The feed address is given to the constructor, so tests can use a mock feed (`MockV3Aggregator`, ETH = $2000) on the local chain where the Sepolia feed does not exist.

## Run

```bash
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeployFundMe.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails.

## Result (theory)

`forge test` result:

```
Ran 8 tests for test/FundMe.t.sol:FundMeTest
[PASS] testFundAddsFunderToArray()
[PASS] testFundFailsWithoutEnoughEth()
[PASS] testFundUpdatesAmountFunded()
[PASS] testMinimumUsdIsFive()
[PASS] testOnlyOwnerCanWithdraw()
[PASS] testOwnerIsDeployer()
[PASS] testWithdrawWithMultipleFunders()
[PASS] testWithdrawWithSingleFunder()
Suite result: ok. 8 passed; 0 failed; 0 skipped
```

What each test proves:

- **Minimum is $5:** `MINIMUM_USD` is 5e18.
- **Owner is deployer:** `i_owner` is the address that deployed the contract.
- **Fund fails without enough ETH:** `fund()` with no ETH reverts.
- **Fund records amount:** after funding 0.1 ETH, `addressToAmountFunded` shows 0.1 ETH for that user.
- **Fund records funder:** the user's address is saved in the `funders` list.
- **Only owner can withdraw:** a normal user calling `withdraw()` reverts.
- **Withdraw, single funder:** the contract balance becomes 0 and the owner receives the funded ETH.
- **Withdraw, multiple funders:** with 10 funders, the owner receives all 10 contributions and the contract balance becomes 0.

## When does it revert?

- **Too little ETH:** funding less than $5 worth of ETH reverts with "You need to spend more ETH!".
- **Non-owner withdraw:** anyone other than the owner calling `withdraw()` reverts with `NotOwner()`.
- **Withdraw call failed:** if sending the balance to the owner fails, `withdraw()` reverts with "Call failed".

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi ETH move nahi hota.*
