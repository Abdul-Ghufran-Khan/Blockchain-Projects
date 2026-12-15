![Animated scene](./scene.gif)

# Assignment 15 — Delegatecall

One contract borrows another contract's code and runs it on its own storage. The code comes from `Logic`, but the values change in `DelegatecallCaller`, and `msg.sender` stays the original user.

*Roman Urdu: Code dusre contract ka chalta hai, lekin number apne contract me badalta hai. Bhejne wala bhi asal user hi rehta hai, beech wala contract nahi banta.*

## What this project does

- `src/Delegatecall.sol` has two contracts: `Logic` (the borrowed code) and `DelegatecallCaller` (the contract whose storage changes).
- `setNumberViaDelegatecall(42)` runs `Logic.setNumber` through `delegatecall`: `caller.number()` becomes 42, `logic.number()` stays 0.
- `setNumberViaCall(99)` is only for comparison, using a normal `call`: `logic.number()` becomes 99, `caller.number()` stays 0, and inside `Logic` the `msg.sender` is the caller contract.
- `execute(data)` is a generic owner-only `delegatecall` to the logic contract. If the logic code reverts, the same revert reason comes back (it is bubbled up, not hidden).
- `setLogic(address)` is owner-only and rejects the zero address.

*Roman Urdu: `delegatecall` me code udhaar ka, storage apni. Normal `call` me code bhi dusre ka aur storage bhi dusre ki.*

## Storage layout — the most important rule

`delegatecall` writes by slot number, not by variable name. Both contracts keep the same first slots:

| Slot | `Logic` | `DelegatecallCaller` |
|---|---|---|
| 0 | `number` | `number` |
| 1 | `lastCaller` | `lastCaller` |
| 2 | — | `logic` |
| 3 | — | `owner` |

If the order in one contract changes, the borrowed code writes into the wrong slot of the caller. This is exactly how proxy contracts (assignment 16, UUPS) work, and why their storage layout must never break.

*Roman Urdu: Naam nahi, slot number dekha jata hai. Order badla to value ghalat jagah likhi jayegi.*

## How it differs from 14 and 16

- **14 Low-Level Call** uses `call` to send ETH and call functions on other contracts: their storage changes, `msg.sender` becomes the calling contract.
- **15 Delegatecall (this)** runs the other contract's code on this contract's storage: `msg.sender` and `msg.value` stay the original ones.
- **16 UUPS Proxy** is built on `delegatecall`: the proxy holds the storage and address, the implementation holds the code, and upgrading means pointing the proxy at new code.

## Safety

Borrowed code can rewrite this contract's storage, including `owner` if the layout allowed it. That is why `execute` and `setLogic` are owner-only here, and why in real projects the logic address must only ever point to trusted, checked code.

*Roman Urdu: Udhaar ka code apni storage badal sakta hai, is liye logic sirf owner badal sakta hai aur code bharose wala hona chahiye.*

## Run

```bash
forge test
```

No OpenZeppelin install is needed; it only uses `forge-std`, which `forge init` already installs.

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeployDelegatecall.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails. The script deploys `Logic` first, then `DelegatecallCaller` with the logic address. After deploying, `setNumberViaDelegatecall` on the caller changes the caller's `number`, while the logic contract's `number` stays 0.

## Result (theory)

`forge test` result:

```
Ran 7 tests for test/Delegatecall.t.sol:DelegatecallTest
[PASS] testDelegatecallChangesCallerStorageNotLogic()
[PASS] testDelegatecallKeepsOriginalMsgSender()
[PASS] testExecuteRunsLogicCodeInCallerStorage()
[PASS] testNormalCallChangesLogicStorageNotCaller()
[PASS] testOnlyOwnerCanExecuteAndSetLogic()
[PASS] testRevertFromLogicBubblesUp()
[PASS] testZeroLogicAddressReverts()
Suite result: ok. 7 passed; 0 failed; 0 skipped
```

What each test proves:

- **Caller storage:** `delegatecall` sets the caller's `number` to 42; the logic contract's `number` stays 0.
- **Original sender:** when a user calls through the caller, `lastCaller` records the user, not the caller contract.
- **Normal call comparison:** `call` sets the logic contract's `number` to 99 and records the caller contract as `lastCaller`; the caller's `number` stays 0.
- **Generic execute:** owner can run any logic function in the caller's storage.
- **Revert bubbles:** `Logic.fail()` reverts with "Logic failed" and that exact reason reaches the caller.
- **Owner only:** a stranger calling `execute` or `setLogic` reverts.
- **Zero address:** deploying or setting a zero logic address reverts.

## When does it revert?

- **Not owner:** a stranger calls `execute` or `setLogic` — reverts with "Not owner".
- **Zero logic address:** constructor or `setLogic` gets `address(0)` — reverts with "Zero logic address".
- **Logic code reverts:** for example `execute` runs `fail()` — the logic contract's own reason ("Logic failed") is bubbled up unchanged.
- **No revert data:** if the borrowed code fails without a reason, it reverts with "Delegatecall failed".

*Roman Urdu: Stranger `execute` ya `setLogic` chalaye to revert, zero address do to revert, aur logic code fail ho to usi ki wajah wapas aati hai.*
