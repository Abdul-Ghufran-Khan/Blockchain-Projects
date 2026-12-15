![Animated scene](./scene.gif)

# Assignment 09 — Decentralized Lottery

Entry fees are paid in test USDC. Chainlink Automation starts the draw when the entry period ends, and Chainlink VRF selects the winner. The winner receives the full USDC pot, then the next round opens.

*Roman Urdu: Log USDC de kar lottery me aate hain. Time khatam ho to Automation draw shuru karta hai, VRF winner chunta hai, winner ko saara pot milta hai, phir naya round khul jata hai.*

## What this contract does

- `enterLottery(amount)` takes more than **3 USDC** (USDC has 6 decimals, so 4 USDC = 4,000,000). The player must first `approve` the lottery to spend their USDC.
- `checkUpkeep()` is the Chainlink Automation check: the lottery is open, the interval has passed, there is at least one player, and the pot is not empty.
- `performUpkeep()` is called by Chainlink Automation when the entry period ends. It sets the state to CALCULATING and requests random words from Chainlink VRF.
- `fulfillRandomWords()` is called by Chainlink VRF with the random number. It picks `randomWords[0] % players.length` as the winner, pays the whole USDC pot to the winner, clears the players and pot, sets the state back to OPEN, and resets the timer for the next round.

*Roman Urdu: Automation time dekh kar draw shuru karta hai, VRF sach me random number deta hai taake koi cheating na kar sake.*

## Run

```bash
forge test
```

Tests use a mock VRF coordinator and MockUSDC on the local chain. On Sepolia, HelperConfig uses the real Chainlink VRF coordinator, the real USDC token, and the funded VRF subscription.

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeployUSDCLottery.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails.

## Result (theory)

`forge test` result:

```
Ran 7 tests for test/USDCLottery.t.sol:USDCLotteryTest
[PASS] testCheckUpkeepFalseWithoutPlayers()
[PASS] testCheckUpkeepTrueAfterIntervalWithPlayer()
[PASS] testEnterRecordsPlayerAndPot()
[PASS] testEnterRevertsIfAmountTooSmall()
[PASS] testFulfillPicksWinnerPaysPotAndOpensNextRound()
[PASS] testPerformUpkeepRevertsIfNotNeeded()
[PASS] testPerformUpkeepSetsCalculatingAndEmitsRequestId()
Suite result: ok. 7 passed; 0 failed; 0 skipped
```

What each test proves:

- **Entry too small reverts:** entering 3 USDC or less reverts, entry must be more than 3 USDC.
- **Entry records player and pot:** after entering 4 USDC, the player is saved and the pot is 4 USDC.
- **Automation check, no players:** `checkUpkeep` is false when nobody entered, even after the interval.
- **Automation check, ready:** `checkUpkeep` is true after the interval when a player entered.
- **Perform upkeep too early reverts:** `performUpkeep` reverts when upkeep is not needed.
- **Perform upkeep starts draw:** state becomes CALCULATING and a VRF request ID is emitted.
- **Fulfill pays winner, next round opens:** the winner receives the pot, state is OPEN again, players and pot are cleared.

## When does it revert?

- **Entry too small:** entering 3 USDC or less reverts with `USDCLottery__SendMoreToEnterLottery`.
- **Lottery not open:** entering while the winner is being calculated reverts with `USDCLottery__LotteryNotOpen`.
- **No allowance:** entering without approving USDC first reverts with `USDCLottery__InsufficientAllowance`.
- **Upkeep not needed:** `performUpkeep` before the interval, or with no players, reverts with `USDCLottery__UpkeepNotNeeded`.
- **Transfer failed:** if the USDC transfer fails, it reverts with `USDCLottery__TransferFailed`.

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi USDC move nahi hota.*
