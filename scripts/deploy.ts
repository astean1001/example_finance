import { ethers } from "hardhat";

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deployer:", deployer.address);

  const ContractFactory = await ethers.getContractFactory("ProtocolToken");
  const token = await ContractFactory.deploy();
  await token.waitForDeployment();

  const address = await token.getAddress();
  console.log("Deployed ProtocolToken at:", address);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});


