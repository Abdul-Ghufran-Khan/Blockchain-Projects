# Blockchain Projects

Solidity and Foundry projects by **Abdul Ghufran**, built while learning smart contract development, token standards, Chainlink services, signatures, proxies, and low-level EVM calls. Projects are tested with Foundry, Anvil, and the Sepolia testnet.

Folders are numbered by the Blockchain & Smart Contract Development Assignment List (1–21). Every assignment is a separate Foundry project, except 01, which is README only.

## Projects

| Assignment | Project | Description |
| --- | --- | --- |
| 01 | [01-Blockchain-Fundamentals](./01-Blockchain-Fundamentals) | README only. Introduction to Blockchain, Bitcoin, and Ethereum. |
| 02 | [02-Solidity-Programming](./02-Solidity-Programming) | A SimpleStorage contract for storing and retrieving a number and people, an AddFiveStorage contract that inherits from it and adds 5 to the stored value, and a StorageFactory that creates and manages multiple SimpleStorage contracts. |
| 03 | [03-Fund-Me-Contract](./03-Fund-Me-Contract) | A FundMe crowdfunding contract that accepts ETH only when its USD value meets a minimum amount, using a Chainlink price feed through PriceConverter. It also includes explainer contracts and a zkSync version. |
| 04 | [04-ERC20-Token](./04-ERC20-Token) | An ERC-20 token (AG Token, AG), 18 decimals, 6,000,000 supply minted to the owner. Transfer tokens between two wallets, then use approve and transferFrom to let another address spend a limited amount. |
| 05 | [05-ERC721-NFT](./05-ERC721-NFT) | An ERC-721 NFT collection (AG NFT, AGN). Mint two NFTs with distinct token IDs, transfer one to another wallet, and use ownerOf to show who owns each token. |
| 08 | [08-Foundry](./08-Foundry) | A basic Foundry SimpleStorage project for storing and retrieving a favorite number and adding people with their favorite numbers. |
| 09 | [09-Decentralized-Lottery](./09-Decentralized-Lottery) | A USDC lottery where players approve and enter USDC, Chainlink VRF selects the winner, and the winner receives the full USDC pot. |
| 10 | [10-Multisignature-Wallet](./10-Multisignature-Wallet) | A 2-of-3 multi-signature wallet built with Foundry and Solidity on Sepolia, requiring approval from 2 of 3 owners to execute ETH and ERC-20 token (USDC) transactions. |
| 13 | [13-EIP-3009](./13-EIP-3009) | An EIP-3009 gasless USDC transfer project using `transferWithAuthorization`, where a signed authorization allows another account to submit the transfer on-chain. |
| 14 | [14-Low-Level-Call](./14-Low-Level-Call) | A Foundry project demonstrating Solidity low-level `call()` to send ETH and invoke a Receiver contract's `setNumber` and `setMessage` functions without a direct interface, tested locally on Anvil with a JavaScript demo script. |
| 16 | [16-UUPS-Proxy](./16-UUPS-Proxy) | A UUPS upgradeable proxy project where BoxV1 is upgraded to BoxV2 to add an increment function while keeping the same proxy address and stored data, with Foundry scripts and a JavaScript demo. |

Note: `04-ERC-Standards` is still in the repo for now. It holds the DynamicFactory code that will be split into 06-NFT-Marketplace and 07-Factory-Contract. It will be deleted after that split.

## Not yet built

06 NFT Marketplace, 07 Factory Contract, 11 EIP-191, 12 EIP-712, 15 Delegatecall, 17 Wrapped Ethereum, 18 Collateral-Backed Stablecoin, 19 Custom Stablecoin, 20 Chainlink CCIP Bridge, 21 Custom Cross-Chain Bridge.

## Notes

- `.env` files, private keys, `node_modules/`, `lib/`, `out/`, and `cache/` are not included in this repository.
- Foundry dependencies must be installed before building projects that use external libraries. Run `forge install OpenZeppelin/openzeppelin-contracts` inside each project folder, then `forge test`.
- To deploy on Sepolia, load the project's `.env` file first with `source .env`, then run the project's deploy script with `--broadcast`.
