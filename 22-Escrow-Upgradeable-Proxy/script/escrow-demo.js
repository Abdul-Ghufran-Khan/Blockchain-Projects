require("dotenv").config();
const { ethers } = require("ethers");

const ABI = [
  "function createEscrow(address seller,address arbitrator,uint256 amount) returns (uint256)",
  "function depositFunds(uint256 id) payable",
  "function getEscrow(uint256 id) view returns (address buyer,address seller,address arbitrator,uint256 amount,uint8 state)",
  "function version() view returns (uint256)",
];

async function main() {
  const provider = new ethers.JsonRpcProvider(process.env.SEPOLIA_RPC_URL);
  const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
  const escrow = new ethers.Contract(process.env.CONTRACT_ADDRESS, ABI, wallet);

  console.log("Version:", (await escrow.version()).toString());
  const amount = ethers.parseEther("0.001");
  const createTx = await escrow.createEscrow(process.env.SELLER, process.env.ARBITRATOR, amount);
  await createTx.wait();
  console.log("Escrow created, tx:", createTx.hash);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
