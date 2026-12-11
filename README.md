# Blockchain Projects

Solidity, Remix, and Foundry projects by **Abdul Ghufran**, built while learning smart contract development, token standards, Chainlink services, signatures, proxies, and low-level EVM calls. Projects were tested with Remix, Foundry, Anvil, and the Sepolia testnet.

Folders are numbered by the Blockchain & Smart Contract Development Assignment List (1–17). This repo has the 9 assignments with a completed project.

## Projects

| Assignment | Project | Description |
| --- | --- | --- |
| 02 | [02-Solidity-Programming](./02-Solidity-Programming) | A SimpleStorage contract for storing and retrieving a number and people, an AddFiveStorage contract that inherits from it and adds 5 to the stored value, and a StorageFactory that creates and manages multiple SimpleStorage contracts. |
| 03 | [03-Fund-Me-Contract](./03-Fund-Me-Contract) | A FundMe crowdfunding contract that accepts ETH only when its USD value meets a minimum amount, using a Chainlink price feed through PriceConverter. It also includes explainer contracts and a zkSync version. |
| 04 | [04-ERC-Standards](./04-ERC-Standards) | A MarketplaceFactory that creates a new ERC-20 token, ERC-721 NFT collection, and shop contract for each project with custom names, symbols, supplies, and NFT price. NFT ownership is transferred to the shop so it can mint NFTs for buyers. |
| 05 | [05-Foundry](./05-Foundry) | A basic Foundry SimpleStorage project for storing and retrieving a favorite number and adding people with their favorite numbers. |
| 06 | [06-Lottery-Contract](./06-Lottery-Contract) | An ETH raffle/lottery using Chainlink VRF for a verifiable random winner and Chainlink Automation upkeep, with deploy, enter, upkeep, and winner-check scripts. It also includes a SimpleLottery learning version without Chainlink. |
| 07 | [07-Multisignature-Wallet](./07-Multisignature-Wallet) | A 2-of-3 multi-signature wallet built with Foundry and Solidity on Sepolia, requiring approval from 2 of 3 owners to execute ETH and ERC-20 token (USDC) transactions. |
| 10 | [10-EIP-3009](./10-EIP-3009) | An EIP-3009 gasless USDC transfer project using `transferWithAuthorization`, where a signed authorization allows another account to submit the transfer on-chain. |
| 11 | [11-Low-Level-Call](./11-Low-Level-Call) | A Foundry project demonstrating Solidity low-level `call()` to send ETH and invoke a Receiver contract's `setNumber` and `setMessage` functions without a direct interface, tested locally on Anvil with a JavaScript demo script. |
| 13 | [13-UUPS-Proxy](./13-UUPS-Proxy) | A UUPS upgradeable proxy project where BoxV1 is upgraded to BoxV2 to add an increment function while keeping the same proxy address and stored data, with Foundry scripts and a JavaScript demo. |

## Notes

- `.env` files, private keys, `node_modules/`, `lib/`, `out/`, and `cache/` are not included in this repository.
- Foundry dependencies must be installed before building projects that use external libraries.
