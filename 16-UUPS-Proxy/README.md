![Animated scene](./scene.gif)

# Assignment 16 — UUPS Upgradeable Proxy

A counter is deployed behind a UUPS proxy. The value is set through the proxy, then the contract is upgraded to V2 which adds a new function. The proxy address stays the same and the old value is preserved.

*Roman Urdu: Proxy ka address wahi rehta hai, peeche wala contract badal jata hai. Purani value bhi wahi rehti hai, naya function bhi aa jata hai.*

## What this project does

- `src/BoxV1.sol` is version 1: `number`, `setNumber`, and `initialize`. It uses OpenZeppelin `UUPSUpgradeable` and `OwnableUpgradeable`, and only the owner can authorize an upgrade.
- `src/BoxV2.sol` is version 2: everything in V1 plus a new `increment()` function.
- The proxy is an OpenZeppelin `ERC1967Proxy`. Users always call the proxy address; the proxy forwards calls to the current implementation.
- `script/DeployUUPS.s.sol` deploys BoxV1 and the proxy, initializing the number to 42.
- `script/SetNumber.s.sol`, `script/UpgradeUUPS.s.sol`, and `script/CheckUUPS.s.sol` set the value, upgrade to V2, and check the result. `script/uups-demo.js` is the JavaScript demo.

*Roman Urdu: Dukaan ka board aur number wahi, andar wala system naya ho gaya.*

## Run

```bash
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeployUUPS.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails.

## Result (theory)

`forge test` result:

```
Ran 5 tests for test/UUPSProxy.t.sol:UUPSProxyTest
[PASS] testIncrementNotAvailableInV1()
[PASS] testNewIncrementFunctionAfterUpgrade()
[PASS] testNonOwnerCannotUpgrade()
[PASS] testSetValueThroughProxy()
[PASS] testUpgradeToV2KeepsProxyAddressAndValue()
Suite result: ok. 5 passed; 0 failed; 0 skipped
```

What each test proves:

- **Set through proxy:** the proxy starts at 42 and `setNumber(100)` through the proxy works.
- **Upgrade keeps address and value:** after upgrading to V2, the proxy address is the same and the number is still 100.
- **New function:** after the upgrade, `increment()` works and the number becomes 101.
- **Not in V1:** calling `increment()` before the upgrade fails.
- **Only owner upgrades:** a non-owner trying to upgrade reverts.

## When does it revert?

- **Non-owner upgrade:** upgrading from another wallet reverts with `Ownable: caller is not the owner`.
- **Initialize twice:** calling `initialize` again after deployment reverts, because it can only run once.
- **Missing function:** calling a V2 function like `increment()` while still on V1 fails.

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi change save nahi hota.*
