![Animated scene](./scene.gif)

# Assignment 02 — Solidity Programming

A contract stores a value. The user updates it, and the contract emits an event when the value changes.

*Roman Urdu: Contract ek number save karta hai. Jab number change hota hai, event nikalta hai taake pata chale value badal gayi hai.*

## What these contracts do

- `SimpleStorage` stores one favorite number with `store(number)` and reads it with `retrieve()`.
- `store()` emits `ValueUpdated(newValue)` every time the value changes.
- `addPerson(name, number)` saves a person in a list and in a mapping, and emits `PersonAdded`.
- `AddFiveStorage` inherits from `SimpleStorage` and overrides `store()` so it saves the given number + 5.
- `StorageFactory` creates new `SimpleStorage` contracts, stores a number in one of them with `sfStore()`, and reads it back with `sfGet()`.

*Roman Urdu: store se number save hota hai, retrieve se wahi number wapas milta hai. AddFive wala har number me 5 jama karke save karta hai. Factory naye SimpleStorage contracts banata hai.*

## Reading state vs sending a transaction

- **Reading state** (`retrieve()`, `sfGet()`) is a `view` call. It does not change anything, needs no gas, and does not go into a block.
- **Sending a transaction** (`store()`, `addPerson()`) changes state on-chain. It needs gas, is signed with a private key, and goes into a block.

*Roman Urdu: Sirf parhna free hai, koi change nahi hota. Value change karna transaction hai, usme gas lagti hai aur private key se sign hota hai.*

## Run

```bash
forge test
```

## Deploy (Sepolia)

First load the `.env` file, then deploy:

```bash
source .env
forge script script/DeploySimpleStorage.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

`source .env` loads SEPOLIA_RPC_URL and PRIVATE_KEY into the terminal, otherwise they stay empty and the deploy fails.

## Result (theory)

`forge test` result:

```
Ran 6 tests for test/SimpleStorage.t.sol:SimpleStorageTest
[PASS] testAddFiveStorageAddsFive()
[PASS] testAddPerson()
[PASS] testSfGetOutOfBoundsReverts()
[PASS] testStorageFactoryStoreAndGet()
[PASS] testStoreAndRetrieve()
[PASS] testStoreEmitsEvent()
Suite result: ok. 6 passed; 0 failed; 0 skipped
```

What each test proves:

- **Store and retrieve:** after `store(42)`, `retrieve()` returns 42.
- **Store emits event:** `store(7)` emits `ValueUpdated(7)`.
- **Add person:** after `addPerson("Abdul", 10)`, the mapping returns 10 for "Abdul".
- **AddFive adds five:** after `store(10)` on AddFiveStorage, `retrieve()` returns 15.
- **StorageFactory:** a new contract is created, `sfStore(0, 99)` saves 99, and `sfGet(0)` returns 99.
- **Out of bounds reverts:** `sfGet(0)` before any contract is created reverts.

## When does it revert?

- **Wrong index:** `sfStore()` or `sfGet()` with an index that does not exist reverts, because there is no contract at that index.
- There is no owner check in these contracts, so anyone can call `store()` and `addPerson()`.

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi value change nahi hoti.*
