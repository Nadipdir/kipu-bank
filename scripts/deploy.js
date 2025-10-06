const hre = require("hardhat");


const BANK_CAP = 1000000000000000000n; // 1 ETH in Wei (example)
const MAX_WITHDRAWAL_PER_TX = 10000000000000000n; // 0.01 ETH in Wei (example)

async function main() {
  const KipuBank = await hre.ethers.getContractFactory("KipuBank");
  const kipuBank = await KipuBank.deploy(BANK_CAP, MAX_WITHDRAWAL_PER_TX);

  await kipuBank.waitForDeployment();

  const deployedAddress = await kipuBank.getAddress();

  console.log(`KipuBank deployed to address: ${deployedAddress}`);


}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});