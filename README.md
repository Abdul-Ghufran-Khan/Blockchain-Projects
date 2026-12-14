# Blockchain Projects

Solidity and Foundry projects by **Abdul Ghufran**, built while learning smart contract development, token standards, Chainlink services, signatures, proxies, and low-level EVM calls. Projects are tested with Foundry, Anvil, and the Sepolia testnet.

Folders are numbered by the Blockchain & Smart Contract Development Assignment List (1–21). Every assignment is a separate Foundry project, except 01, which is README only.

## Projects

| Assignment | Project | Status | Description |
| --- | --- | --- | --- |
| 01 | [01-Blockchain-Fundamentals](./01-Blockchain-Fundamentals) | Done | README only. Introduction to Blockchain, Bitcoin, and Ethereum. |
| 02 | [02-Solidity-Programming](./02-Solidity-Programming) | Done | SimpleStorage stores and updates a value and emits an event when it changes, with AddFiveStorage and StorageFactory. Reading state is free, sending a transaction changes state. |
| 03 | [03-Fund-Me-Contract](./03-Fund-Me-Contract) | Done | FundMe accepts ETH contributions worth at least $5 using a Chainlink price feed, records each funder, and only the owner can withdraw. |
| 04 | [04-ERC20-Token](./04-ERC20-Token) | Done | An ERC-20 token (AG Token, AG), 18 decimals, 6,000,000 supply minted to the owner. Transfer between wallets, then approve and transferFrom for a limited spend. |
| 05 | [05-ERC721-NFT](./05-ERC721-NFT) | Done | An ERC-721 NFT collection (AG NFT, AGN). Mint two NFTs with distinct token IDs, transfer one to another wallet, and check ownerOf. |
| 06 | [06-NFT-Marketplace](./06-NFT-Marketplace) | Done | A buyer approves 5 ERC-20 tokens, pays the marketplace, and receives one newly minted NFT. Payment and owner of the new token ID are checked. |
| 07 | [07-Factory-Contract](./07-Factory-Contract) | Done | A factory deploys a new ERC-20 token, NFT collection, and marketplace in one transaction and records the addresses so the creator can find the project. |
| 08 | [08-Foundry](./08-Foundry) | Done | Foundry development, testing, and deployment with a Counter contract: forge build, tests for a successful call and a revert call, Anvil deploy, Cast read, and a Sepolia deploy script. |
| 09 | [09-Decentralized-Lottery](./09-Decentralized-Lottery) | Done | Entry fees in test USDC, Chainlink Automation starts the draw when the entry period ends, Chainlink VRF selects the winner, the winner receives the full pot, and the next round opens. |
| 10 | [10-Multisignature-Wallet](./10-Multisignature-Wallet) | Done | A 2-of-3 multisignature wallet. One approval is not enough, two distinct owners must confirm, and a completed payment executes only once. |
| 11 | [11-EIP-191-Signed-Data](./11-EIP-191-Signed-Data) | Done | EIP-191 signed data: a plain-text message is signed in a wallet, the contract recovers the signer, and changing one word makes verification fail. |
| 12 | [12-EIP-712-Typed-Data](./12-EIP-712-Typed-Data) | Done | EIP-712 typed data: a payment message with recipient and amount, signed with a domain identifying the chain and verifying contract, verified on-chain. Includes a JavaScript signing demo. |
| 13 | [13-EIP-3009](./13-EIP-3009) | Done | EIP-3009 transfer with authorization: the holder signs recipient, amount, validity window, and a unique nonce, a second wallet submits and pays gas, and the authorization works only once. |
| 14 | [14-Low-Level-Call](./14-Low-Level-Call) | Done | Low-level `call()` from one contract to another, checking the success flag and returned data, and inspecting the other contract's storage. |
| 16 | [16-UUPS-Proxy](./16-UUPS-Proxy) | Done | UUPS upgradeable proxy: set a value through the proxy, upgrade to V2 adding a function, and check the same proxy address keeps the old value. |

## Not yet built

15 Delegatecall, 17 Wrapped Ethereum, 18 Collateral-Backed Stablecoin, 19 Custom Stablecoin, 20 Chainlink CCIP Bridge, 21 Custom Cross-Chain Bridge.

## Notes

- `.env` files, private keys, `node_modules/`, `lib/`, `out/`, and `cache/` are not included in this repository.
- Foundry dependencies must be installed before building projects that use external libraries, then run `forge test` inside the project folder.
- To deploy on Sepolia, load the project's `.env` file first with `source .env`, then run the project's deploy script with `--broadcast`.
