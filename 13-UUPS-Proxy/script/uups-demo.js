const { ethers } = require("ethers");
const fs = require("fs");

async function main() {
  const provider = new ethers.JsonRpcProvider("https://ethereum-sepolia-rpc.publicnode.com");
  const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);

  const v1Artifact = JSON.parse(fs.readFileSync("./out/BoxV1.sol/BoxV1.json", "utf8"));
  const v2Artifact = JSON.parse(fs.readFileSync("./out/BoxV2.sol/BoxV2.json", "utf8"));
  const proxyArtifact = JSON.parse(fs.readFileSync("./out/ERC1967Proxy.sol/ERC1967Proxy.json", "utf8"));

  const v1Factory = new ethers.ContractFactory(v1Artifact.abi, v1Artifact.bytecode.object, wallet);
  const v1 = await v1Factory.deploy();
  await v1.waitForDeployment();
  console.log("BoxV1:", await v1.getAddress());

  const initData = v1.interface.encodeFunctionData("initialize", [42]);
  const proxyFactory = new ethers.ContractFactory(proxyArtifact.abi, proxyArtifact.bytecode.object, wallet);
  const proxy = await proxyFactory.deploy(await v1.getAddress(), initData);
  await proxy.waitForDeployment();
  const proxyAddress = await proxy.getAddress();
  console.log("Proxy:", proxyAddress);

  const boxV1 = new ethers.Contract(proxyAddress, v1Artifact.abi, wallet);
  console.log("Proxy number (after initialize):", (await boxV1.number()).toString());

  await (await boxV1.setNumber(100)).wait();
  console.log("Proxy number (after setNumber):", (await boxV1.number()).toString());

  const v2Factory = new ethers.ContractFactory(v2Artifact.abi, v2Artifact.bytecode.object, wallet);
  const v2 = await v2Factory.deploy();
  await v2.waitForDeployment();
  console.log("BoxV2:", await v2.getAddress());

  await (await boxV1.upgradeTo(await v2.getAddress())).wait();

  const boxV2 = new ethers.Contract(proxyAddress, v2Artifact.abi, wallet);
  console.log("Proxy number (after upgrade):", (await boxV2.number()).toString());
  console.log("Proxy address:", proxyAddress);

  await (await boxV2.increment()).wait();
  console.log("Proxy number (after increment):", (await boxV2.number()).toString());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});