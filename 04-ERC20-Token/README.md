![Animated scene](./scene.gif)

# Assignment 04 — ERC-20 Token

Create a fungible token. Transfer tokens between two wallets, then use approve and transferFrom to let another address spend a limited amount.

Token: AG Token (AG), 18 decimals, 6,000,000 supply minted to the owner on deploy.

*Roman Urdu: Ye ek fungible token hai. Matlab har token ek jaisa hai, jaise har 10 rupee ka note ek jaisa hota hai.*

## What this contract does

- `DynamicToken` is an ERC-20 token built with OpenZeppelin ERC20 + Ownable.
- On deploy, the full supply (6,000,000 AG) is minted to the owner.
- `transfer` sends tokens from one wallet to another.
- `approve` lets the owner allow another address to spend a limited amount.
- `transferFrom` lets that allowed address spend the approved amount to a third wallet.
- `decimals()` returns 18, so 1 AG = 1,000,000,000,000,000,000 smallest units.

*Roman Urdu: Transfer se token ek wallet se dusre wallet jata hai. Approve se owner kisi ko limit deta hai, aur transferFrom se wo allowed banda us limit tak token bhej sakta hai.*

## Run

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge test
```

## Deploy (Sepolia)

```bash
forge script script/DeployToken.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

## Result (theory)

`forge test` result:

```
Ran 4 tests for test/DynamicToken.t.sol:DynamicTokenTest
[PASS] testApproveAndTransferFrom()
[PASS] testOwnerHasFullSupply()
[PASS] testTransferBetweenWallets()
[PASS] testTransferMoreThanBalanceReverts()
Suite result: ok. 4 passed; 0 failed; 0 skipped
```

What each test proves:

- **Owner has full supply:** owner balance is 6,000,000 AG and total supply is 6,000,000 AG.
- **Transfer between wallets:** owner sends 100 AG to Alice, Alice balance becomes 100 AG.
- **Approve and transferFrom:** owner approves Alice for 50 AG, Alice sends 50 AG to Bob with transferFrom, Bob balance becomes 50 AG and the allowance becomes 0.
- **Transfer more than balance reverts:** the transfer does not happen, the transaction fails.

## When does it revert?

- **Balance se zyada transfer:** if Alice has 0 AG and tries to transfer 1 AG to Bob, the transaction reverts. No token moves.
- **Allowance se zyada transferFrom:** if Alice is approved for 50 AG and tries to transferFrom 60 AG, the transaction reverts.
- **Zero address:** sending tokens to the zero address reverts.

*Roman Urdu: Revert matlab transaction fail ho jati hai, koi token move nahi hota. Ye tab hota hai jab balance ya allowance se zyada bhejne ki koshish karo.*
