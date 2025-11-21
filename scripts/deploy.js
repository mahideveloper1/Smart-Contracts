const hre = require("hardhat");

async function main() {
  const networkName = hre.network.name;
  const isTestnet = networkName === "polygonAmoy";
  const explorerUrl = isTestnet
    ? "https://amoy.polygonscan.com/address/"
    : "https://polygonscan.com/address/";

  console.log(`Starting deployment to ${networkName}...\n`);

  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with account:", deployer.address);

  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log("Account balance:", hre.ethers.formatEther(balance), "MATIC\n");

  // Deploy RewardToken
  console.log("Deploying RewardToken...");
  const RewardToken = await hre.ethers.getContractFactory("RewardToken");
  const rewardToken = await RewardToken.deploy();
  await rewardToken.waitForDeployment();
  const rewardTokenAddress = await rewardToken.getAddress();
  console.log("✅ RewardToken deployed to:", rewardTokenAddress);
  console.log("   Explorer:", `${explorerUrl}${rewardTokenAddress}\n`);

  // Deploy StakingVault
  console.log("Deploying StakingVault...");
  const rewardRate = hre.ethers.parseUnits("1", 18); // 1 token per second as example
  const StakingVault = await hre.ethers.getContractFactory("StakingVault");
  const stakingVault = await StakingVault.deploy(
    rewardTokenAddress, // Using reward token as staking token for simplicity
    rewardTokenAddress,
    rewardRate
  );
  await stakingVault.waitForDeployment();
  const stakingVaultAddress = await stakingVault.getAddress();
  console.log("✅ StakingVault deployed to:", stakingVaultAddress);
  console.log("   Explorer:", `${explorerUrl}${stakingVaultAddress}\n`);

  // Deploy PriceFeedConsumer
  console.log("Deploying PriceFeedConsumer...");
  const PriceFeedConsumer = await hre.ethers.getContractFactory("PriceFeedConsumer");
  const priceFeedConsumer = await PriceFeedConsumer.deploy();
  await priceFeedConsumer.waitForDeployment();
  const priceFeedConsumerAddress = await priceFeedConsumer.getAddress();
  console.log("✅ PriceFeedConsumer deployed to:", priceFeedConsumerAddress);
  console.log("   Explorer:", `${explorerUrl}${priceFeedConsumerAddress}\n`);

  // Add Chainlink price feeds to PriceFeedConsumer
  console.log("Configuring Chainlink price feeds...");

  // Polygon mainnet Chainlink feeds
  const MATIC_USD_FEED = "0xAB594600376Ec9fD91F8e885dADF0CE036862dE0"; // MATIC/USD
  const ETH_USD_FEED = "0xF9680D99D6C9589e2a93a78A04A279e509205945";   // ETH/USD
  const BTC_USD_FEED = "0xc907E116054Ad103354f2D350FD2514433D57F6f";   // BTC/USD

  try {
    await priceFeedConsumer.addPriceFeed("MATIC", MATIC_USD_FEED, 3600);
    console.log("   Added MATIC/USD feed");

    await priceFeedConsumer.addPriceFeed("ETH", ETH_USD_FEED, 3600);
    console.log("   Added ETH/USD feed");

    await priceFeedConsumer.addPriceFeed("BTC", BTC_USD_FEED, 3600);
    console.log("   Added BTC/USD feed\n");
  } catch (error) {
    console.log("   (Price feed configuration can be done later)\n");
  }

  // Fund StakingVault with rewards
  console.log("Funding StakingVault with reward tokens...");
  const fundAmount = hre.ethers.parseUnits("1000000", 18); // 1M tokens
  try {
    await rewardToken.transfer(stakingVaultAddress, fundAmount);
    console.log("   Transferred 1,000,000 RWD tokens to vault\n");
  } catch (error) {
    console.log("   (Funding can be done later)\n");
  }

  console.log("========================================");
  console.log("DEPLOYMENT SUMMARY");
  console.log("========================================");
  console.log("Network:", networkName);
  console.log("RewardToken:", rewardTokenAddress);
  console.log("StakingVault:", stakingVaultAddress);
  console.log("PriceFeedConsumer:", priceFeedConsumerAddress);
  console.log("\nVerify commands:");
  console.log(`npx hardhat verify --network ${networkName} ${rewardTokenAddress}`);
  console.log(`npx hardhat verify --network ${networkName} ${stakingVaultAddress} ${rewardTokenAddress} ${rewardTokenAddress} ${rewardRate}`);
  console.log(`npx hardhat verify --network ${networkName} ${priceFeedConsumerAddress}`);
  console.log("========================================");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
