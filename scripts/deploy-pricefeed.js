const hre = require("hardhat");

async function main() {
  const networkName = hre.network.name;
  const explorerUrl = "https://amoy.polygonscan.com/address/";

  console.log(`Deploying PriceFeedConsumer to ${networkName}...\n`);

  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying with account:", deployer.address);

  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log("Account balance:", hre.ethers.formatEther(balance), "MATIC\n");

  // Deploy PriceFeedConsumer
  console.log("Deploying PriceFeedConsumer...");
  const PriceFeedConsumer = await hre.ethers.getContractFactory("PriceFeedConsumer");
  const priceFeedConsumer = await PriceFeedConsumer.deploy();
  await priceFeedConsumer.waitForDeployment();
  const priceFeedConsumerAddress = await priceFeedConsumer.getAddress();

  console.log("✅ PriceFeedConsumer deployed to:", priceFeedConsumerAddress);
  console.log("   Explorer:", `${explorerUrl}${priceFeedConsumerAddress}\n`);

  console.log("========================================");
  console.log("DEPLOYMENT SUMMARY");
  console.log("========================================");
  console.log("Network:", networkName);
  console.log("PriceFeedConsumer:", priceFeedConsumerAddress);
  console.log("\nVerify command:");
  console.log(`npx hardhat verify --network ${networkName} ${priceFeedConsumerAddress}`);
  console.log("========================================");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
