# DeFi Smart Contracts - Deployment Guide

This project contains production-ready DeFi smart contracts for your blockchain developer job application.

## 📋 Contracts Overview

1. **StakingVault.sol** - DeFi staking protocol with rewards
   - Time-weighted rewards calculation
   - Emergency withdrawal mechanism
   - Gas-optimized for production
   - ReentrancyGuard and Pausable security

2. **PriceFeedConsumer.sol** - Chainlink Oracle integration
   - Multi-asset price feed aggregation
   - TWAP (Time-Weighted Average Price) calculation
   - Stale price detection
   - Real-world DeFi data integration

3. **RewardToken.sol** - ERC20 token with minting/burning
   - Standard compliant token
   - Supply cap enforcement
   - Owner-controlled minting

## 🚀 Deployment Steps

### Step 1: Install MetaMask (if not already installed)

Since Phantom is primarily for Solana, you'll need MetaMask for Ethereum-compatible chains:

1. Install MetaMask browser extension: https://metamask.io/
2. Create a new wallet or import existing one
3. Add Polygon Mainnet to MetaMask:
   - Network Name: Polygon Mainnet
   - RPC URL: https://polygon-rpc.com/
   - Chain ID: 137
   - Currency Symbol: MATIC
   - Block Explorer: https://polygonscan.com/

### Step 2: Get MATIC tokens

You need ~$1 worth of MATIC for gas fees:

**Option A: Buy directly in MetaMask**
- Use MetaMask's "Buy" feature
- Choose Polygon network
- Minimum: $5-10 worth

**Option B: Bridge from another chain**
- Use https://wallet.polygon.technology/
- Bridge ETH/USDC to Polygon

**Option C: Exchange transfer**
- Buy MATIC on Binance/Coinbase
- Withdraw to your MetaMask address on Polygon network

### Step 3: Configure Environment Variables

1. Copy the example env file:
   ```bash
   copy .env.example .env
   ```

2. Get your private key from MetaMask:
   - Click your account icon → Account Details
   - Click "Export Private Key"
   - Enter your password
   - **⚠️ NEVER share this with anyone!**

3. Get PolygonScan API key (for contract verification):
   - Go to: https://polygonscan.com/
   - Sign up/login
   - Go to: https://polygonscan.com/myapikey
   - Create new API key

4. Edit `.env` file and add:
   ```
   PRIVATE_KEY=your_private_key_here_without_0x
   POLYGONSCAN_API_KEY=your_polygonscan_api_key
   POLYGON_RPC_URL=https://polygon-rpc.com/
   ```

### Step 4: Deploy Contracts

Run the deployment script:
```bash
npx hardhat run scripts/deploy.js --network polygon
```

This will deploy all 3 contracts and output:
- Contract addresses
- PolygonScan explorer links
- Verification commands

**Expected cost:** ~$0.50-1.00 in MATIC

### Step 5: Verify Contracts on PolygonScan

After deployment, verify each contract (commands will be shown in deployment output):

```bash
npx hardhat verify --network polygon <CONTRACT_ADDRESS> <CONSTRUCTOR_ARGS>
```

Example:
```bash
npx hardhat verify --network polygon 0x123...
```

## 📝 For Your Job Application

After deployment, you'll have:

### Mainnet Contract Addresses (what they asked for):
1. **StakingVault:** `0x...` (PolygonScan link)
2. **PriceFeedConsumer:** `0x...` (PolygonScan link)
3. **RewardToken:** `0x...` (PolygonScan link)

### What to Submit:
```
1. StakingVault Contract
   Address: 0x...
   Explorer: https://polygonscan.com/address/0x...
   Description: DeFi staking vault with time-weighted rewards

2. PriceFeedConsumer Contract
   Address: 0x...
   Explorer: https://polygonscan.com/address/0x...
   Description: Chainlink oracle price feed aggregator with TWAP

3. RewardToken Contract
   Address: 0x...
   Explorer: https://polygonscan.com/address/0x...
   Description: ERC20 token with capped supply
```

## 🎯 Why These Contracts Are Perfect for the Job

The job requires:
- ✅ **DeFi protocol experience** → StakingVault shows AMM/staking knowledge
- ✅ **Oracle integration** → PriceFeedConsumer uses Chainlink (job mentions oracles!)
- ✅ **Security-first mindset** → ReentrancyGuard, Pausable, gas optimization
- ✅ **Mainnet deployments** → You'll have 3 verified mainnet contracts
- ✅ **Multi-chain ready** → Works on Ethereum, Polygon, BSC, etc.

## 🔧 Troubleshooting

**"Insufficient funds"**
- Make sure you have at least 1 MATIC in your wallet

**"Nonce too high"**
- Reset MetaMask: Settings → Advanced → Reset Account

**"Contract verification failed"**
- Wait 1-2 minutes after deployment
- Make sure constructor arguments match exactly

**Compilation issues**
- Run: `npm install --legacy-peer-deps`
- Then try deployment again

## 📚 Additional Resources

- Hardhat docs: https://hardhat.org/
- Polygon docs: https://docs.polygon.technology/
- Chainlink feeds: https://docs.chain.link/data-feeds/price-feeds/addresses?network=polygon
- OpenZeppelin: https://docs.openzeppelin.com/contracts/

## 🔐 Security Notes

- Never commit `.env` file to git
- Never share your private key
- The `.gitignore` file is configured to protect sensitive data
- After getting the job, these test contracts can stay deployed or you can abandon them (no need to interact further)
