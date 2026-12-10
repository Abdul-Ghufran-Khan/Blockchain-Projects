# Blockchain Projects

Solidity, Remix, and Foundry projects by **Abdul Ghufran**, built while learning smart contract development, token standards, Chainlink services, signatures, proxies, and low-level EVM calls. Projects were tested with Remix, Foundry, Anvil, and the Sepolia testnet.

## Remix / Solidity Projects

| Project | Description |
| --- | --- |
| [remix-storage-factory-cu-main](./remix-storage-factory-cu-main) | A SimpleStorage contract for storing and retrieving a number and people, an AddFiveStorage contract that inherits from it and adds 5 to the stored value, and a StorageFactory that creates and manages multiple SimpleStorage contracts. |
| [3-remix-fund-me-cu-main](./3-remix-fund-me-cu-main) | A FundMe crowdfunding contract that accepts ETH only when its USD value meets a minimum amount, using a Chainlink price feed through PriceConverter. It also includes explainer contracts and a zkSync version. |
| [AGK-Token-To-NFT](./AGK-Token-To-NFT) | A three-contract token-to-NFT project with an ERC-20 token, an ERC-721 NFT, and a TokenToNFT contract. A user approves and pays tokens, and the contract automatically mints an NFT to the buyer. |
| [DynamicFactory](./DynamicFactory) | A MarketplaceFactory that creates a new ERC-20 token, ERC-721 NFT collection, and shop contract for each project with custom names, symbols, supplies, and NFT price. NFT ownership is transferred to the shop so it can mint NFTs for buyers. |

## Foundry Projects

| Project | Description |
| --- | --- |
| [foundry/foundry-simple-storage](./foundry/foundry-simple-storage) | A basic Foundry SimpleStorage project for storing and retrieving a favorite number and adding people with their favorite numbers. |
| [foundry/6-foundry-smart-contract-lottery-cu](./foundry/6-foundry-smart-contract-lottery-cu) | An ETH raffle/lottery using Chainlink VRF for a verifiable random winner and Chainlink Automation upkeep, with deploy, enter, upkeep, and winner-check scripts. It also includes a SimpleLottery learning version without Chainlink. |
| [foundry/7-foundry-multisig-wallet](./foundry/7-foundry-multisig-wallet) | A 2-of-3 multi-signature wallet built with Foundry and Solidity on Sepolia, requiring approval from 2 of 3 owners to execute ETH and ERC-20 token (USDC) transactions. |
| [foundry/foundry-usdc-lottery](./foundry/foundry-usdc-lottery) | A USDC lottery where players approve and enter USDC, Chainlink VRF selects the winner, and the winner receives the full USDC pot. It includes a MockUSDC contract for testing. |
| [foundry/10-foundry-eip3009](./foundry/10-foundry-eip3009) | An EIP-3009 gasless USDC transfer project using `transferWithAuthorization`, where a signed authorization allows another account to submit the transfer on-chain. |
| [foundry/11-foundry-low-level-call](./foundry/11-foundry-low-level-call) | A Foundry project demonstrating Solidity low-level `call()` to send ETH and invoke a Receiver contract's `setNumber` and `setMessage` functions without a direct interface, tested locally on Anvil with a JavaScript demo script. |
| [foundry/13-foundry-uups-proxy](./foundry/13-foundry-uups-proxy) | A UUPS upgradeable proxy project where BoxV1 is upgraded to BoxV2 to add an increment function while keeping the same proxy address and stored data, with Foundry scripts and a JavaScript demo. |

## Notes

- `.env` files, private keys, `node_modules/`, `lib/`, `out/`, and `cache/` are not included in this repository.
- Foundry dependencies must be installed before building projects that use external libraries.
