![Animated scene](./scene.gif)

# Assignment 14 — Low-Level Call

Contract A calls a function on Contract B using a low-level `call()`. The success flag is checked, the returned data is read, and Contract B's storage is inspected where the update happened.

*Roman Urdu: Ek contract doosre contract ko `call()` se bulata hai, success check hota hai, wapis aaya data parha jata hai, aur doosre contract ki storage me change dekha jata hai.*

## What this project does

- `src/Receiver.sol` is Contract B. It stores `number` and `message`, with `setNumber`, `setMessage`, and `getNumber`.
- `src/CallDemo.sol` is Contract A. It has no direct interface to Receiver; it builds the call data with `abi.encodeWithSignature` and sends it with `receiver.call(data)`.
- `callSetNumber` and `callSetMessage` check the success flag and revert with `call fail` if it is false.
- `callGetNumber` reads the returned data and decodes it with `abi.decode`.
- `callMissingFunction` calls a function that does not exist, showing the success flag comes back `false` instead of reverting by itself.
- `sendEth` sends ETH with `call{value: ...}`.
- `script/call-demo.js` is the JavaScript demo script.

*Roman Urdu: Low-level call me galti par khud revert nahi hota, success flag false aata hai, isliye flag check karna lazmi hai.*

## Run

```bash
forge test
```

## Result (theory)

`forge test` result:

```
Ran 5 tests for test/CallDemo.t.sol:CallDemoTest
[PASS] testCallGetNumberReadsReturnedData()
[PASS] testCallMissingFunctionSuccessFlagIsFalse()
[PASS] testCallSetMessageUpdatesReceiverStorage()
[PASS] testCallSetNumberUpdatesReceiverStorage()
[PASS] testSendEthWithCall()
Suite result: ok. 5 passed; 0 failed; 0 skipped
```

What each test proves:

- **Set number:** the call succeeds and Receiver storage `number` becomes 42.
- **Set message:** the call succeeds and Receiver storage `message` becomes "hello".
- **Returned data:** `callGetNumber` decodes the returned data and gets 7 back.
- **Success flag:** calling a missing function returns `success = false`.
- **Send ETH:** ETH sent with `call` reaches the Receiver.

## When does it revert?

- **Call fail:** `callSetNumber`, `callSetMessage`, or `callGetNumber` revert with `call fail` when the low-level call's success flag is false.
- **ETH send fail:** `sendEth` reverts with `ETH send fail` when the receiving address rejects the ETH.
- Note: the low-level `call()` itself does not revert on failure; it only returns `success = false`. The `require(success, ...)` check is what makes it revert.

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi change save nahi hota.*
