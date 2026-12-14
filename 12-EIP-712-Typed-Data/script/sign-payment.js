// EIP-712 signing demo with ethers v6.
// 1. Deploy TypedPayment on Sepolia with the Foundry script.
// 2. Put SEPOLIA_RPC_URL, PRIVATE_KEY and CONTRACT_ADDRESS in .env (never commit .env).
// 3. Run: node script/sign-payment.js
require("dotenv").config();
const { ethers } = require("ethers");

async function main() {
  const provider = new ethers.JsonRpcProvider(process.env.SEPOLIA_RPC_URL);
  const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
  const contractAddress = process.env.CONTRACT_ADDRESS;
  const recipient = process.env.RECIPIENT || wallet.address;
  const amount = 100n;
  const network = await provider.getNetwork();

  const domain = {
    name: "TypedPayment",
    version: "1",
    chainId: network.chainId,
    verifyingContract: contractAddress,
  };
  const types = {
    Payment: [
      { name: "recipient", type: "address" },
      { name: "amount", type: "uint256" },
    ],
  };
  const value = { recipient, amount };

  const signature = await wallet.signTypedData(domain, types, value);
  console.log("Signer:", wallet.address);
  console.log("Recipient:", recipient);
  console.log("Amount:", amount.toString());
  console.log("Signature:", signature);

  const abi = [
    "function verify(address recipient, uint256 amount, bytes signature, address expectedSigner) view returns (bool)",
  ];
  const contract = new ethers.Contract(contractAddress, abi, provider);
  const ok = await contract.verify(recipient, amount, signature, wallet.address);
  console.log("Verify on-chain:", ok);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
