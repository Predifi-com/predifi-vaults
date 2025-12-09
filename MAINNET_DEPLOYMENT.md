# Ink Mainnet Oracle Deployment Guide

## 🎯 DEPLOYMENT COMPLETED: 2025-12-10

### Deployed Contract Addresses

All contracts deployed and verified on Ink Mainnet (Chain ID: 57073)

| Feed | Contract Address | Block Explorer |
|------|------------------|----------------|
| **USDC/USD** | `0x7fB505c39D590b60934317fE86378AFe98AF8570` | [View](https://explorer.inkonchain.com/address/0x7fB505c39D590b60934317fE86378AFe98AF8570) |
| **USDT0/USD** | `0xBD14c3333612f1494304397dB7bedE5B50f5FC0B` | [View](https://explorer.inkonchain.com/address/0xBD14c3333612f1494304397dB7bedE5B50f5FC0B) |
| **USDG/USD** | `0xdC2d637e95a104D15c08C667178EE307Cfdd22C8` | [View](https://explorer.inkonchain.com/address/0xdC2d637e95a104D15c08C667178EE307Cfdd22C8) |
| **SOLVBTC/USD** | `0x18ade2B17380Db936CDaFFa22169A92AE0EB6e18` | [View](https://explorer.inkonchain.com/address/0x18ade2B17380Db936CDaFFa22169A92AE0EB6e18) |
| **KBTC/USD** | `0xb0E134113d56d8371E0412382E126214e48938C7` | [View](https://explorer.inkonchain.com/address/0xb0E134113d56d8371E0412382E126214e48938C7) |
| **WETH/USD** | `0xfAFcDFDA97619497D1b0C172EC3896C4ACE0E7a1` | [View](https://explorer.inkonchain.com/address/0xfAFcDFDA97619497D1b0C172EC3896C4ACE0E7a1) |
| **WEETH/USD** | `0x782993bcad49D65A37Fb55629ea1E95F4a5e717e` | [View](https://explorer.inkonchain.com/address/0x782993bcad49D65A37Fb55629ea1E95F4a5e717e) |
| **ezETH/USD** | `0x53ce975c1F613B2f6c76e438567818A5ffA50fEf` | [View](https://explorer.inkonchain.com/address/0x53ce975c1F613B2f6c76e438567818A5ffA50fEf) |

**Deployer/Owner Wallet:** `0x9bC9DFFDa9354EA494661d594c358a89BE0eDc97`

**Network Details:**
- RPC URL: `https://rpc-gel.inkonchain.com`
- Chain ID: `57073`
- Block Explorer: `https://explorer.inkonchain.com`

**Backend Service:**
- VM: `ink-oracle-backend` (GCP e2-micro, us-east1-b)
- Status: ✅ Running (PM2)
- Update Interval: 60 seconds (with deviation triggers)

**Current Status (as of 2025-12-10 23:44 UTC):**
- All 8 oracles operational
- Round 4+ achieved (multiple successful updates)
- Prices fresh (<3 minutes)
- Service stable (no restarts)

---

## Overview
This guide covers deploying 8 custom price feed oracles for Ink mainnet to support lending markets and vaults.

### Feeds to Deploy
**Stablecoins (3)**
- USDC/USD
- USDT0/USD  
- USDG/USD

**BTC Derivatives (2)**
- SOLVBTC/USD
- KBTC/USD

**ETH Derivatives (3)**
- WETH/USD
- WEETH/USD
- ezETH/USD

---

## Prerequisites

### 1. Fund Deployment Wallet
```bash
# You need native INK tokens for:
# - Contract deployment gas (~8 contracts × ~200k gas each)
# - Estimate: ~2M gas total
# Check current gas price and fund accordingly
```

### 2. Fund Backend Updater Wallet
```bash
# The backend service needs native tokens for ongoing price updates
# - ~40k gas per update
# - 8 feeds × updates every ~60s when thresholds are met
# Recommended: Start with 0.1-0.5 INK, monitor and top up as needed
```

### 3. Set Up Environment
```bash
cd predifi-vaults

# Create .env file
cp .env.example .env

# Edit .env and set:
# - PRIVATE_KEY (deployment wallet with funds)
# - OWNER_ADDRESS (who will own the contracts - should be backend wallet)
# - INK_MAINNET_RPC_URL (if different from default)
```

---

## Deployment Steps

### Step 1: Deploy Oracle Contracts

```bash
# Compile contracts
forge build

# Dry run to verify parameters
forge script script/DeployMainnetOracles.s.sol \
  --rpc-url $INK_MAINNET_RPC_URL \
  -vvvv

# Deploy to mainnet
forge script script/DeployMainnetOracles.s.sol \
  --rpc-url $INK_MAINNET_RPC_URL \
  --broadcast \
  --verify \
  -vvvv
```

**✅ DEPLOYED ADDRESSES (2025-12-10):**
```bash
USDC_USD=0x7fB505c39D590b60934317fE86378AFe98AF8570
USDT0_USD=0xBD14c3333612f1494304397dB7bedE5B50f5FC0B
USDG_USD=0xdC2d637e95a104D15c08C667178EE307Cfdd22C8
SOLVBTC_USD=0x18ade2B17380Db936CDaFFa22169A92AE0EB6e18
KBTC_USD=0xb0E134113d56d8371E0412382E126214e48938C7
WETH_USD=0xfAFcDFDA97619497D1b0C172EC3896C4ACE0E7a1
WEETH_USD=0x782993bcad49D65A37Fb55629ea1E95F4a5e717e
ezETH_USD=0x53ce975c1F613B2f6c76e438567818A5ffA50fEf
```

### Step 2: Verify Deployments

```bash
# Verify contract source code on explorer (if --verify didn't work)
forge verify-contract <CONTRACT_ADDRESS> \
  src/custom-oracle/PriceFeedAggregator.sol:PriceFeedAggregator \
  --chain-id 57073 \
  --constructor-args $(cast abi-encode "constructor(address,string,uint8,uint256,uint256,uint256)" \
    $OWNER_ADDRESS "USDC/USD Price Feed" 8 200 60 300)

# Verify owner is set correctly
cast call <CONTRACT_ADDRESS> "owner()" --rpc-url $INK_MAINNET_RPC_URL

# Verify parameters
cast call <CONTRACT_ADDRESS> "maxBpsDelta()" --rpc-url $INK_MAINNET_RPC_URL
cast call <CONTRACT_ADDRESS> "minUpdateDelay()" --rpc-url $INK_MAINNET_RPC_URL
```

---

## Backend Service Setup

### Step 3: Configure Backend for Mainnet

```bash
cd ../ink-oracle-backend

# Update .env
NETWORK=mainnet
INK_MAINNET_RPC_URL=https://rpc-gel.inkonchain.com
PRIVATE_KEY=<backend_wallet_private_key>

# Add deployed oracle addresses
USDC_USD_FEED=0x...
USDT0_USD_FEED=0x...
USDG_USD_FEED=0x...
SOLVBTC_USD_FEED=0x...
KBTC_USD_FEED=0x...
WETH_USD_FEED=0x...
WEETH_USD_FEED=0x...
ezETH_USD_FEED=0x...

UPDATE_INTERVAL_SECONDS=60
LOG_LEVEL=info
NODE_ENV=production
```

### Step 4: Test Backend Locally

```bash
# Install dependencies
npm install

# Test connection and feed verification
node src/index.js
# Should see:
# - Connected to Ink Mainnet RPC
# - Network: MAINNET
# - Loaded 8 feed configurations
# - Verifying contract connections...
# - ✅ All feeds verified
```

### Step 5: Deploy to Production VM

**Option A: Use existing Sepolia VM (switch network)**
```bash
# SSH to VM
gcloud compute ssh ink-oracle-backend --zone=us-east1-b

# Update code
cd ~/ink-oracle-backend
# (Upload updated src/config.js and src/index.js)

# Update .env with mainnet configuration
nano .env
# Set NETWORK=mainnet and add all mainnet feed addresses

# Restart PM2
pm2 restart ink-oracle
pm2 logs ink-oracle --lines 100
```

**Option B: Create new mainnet-specific VM**
```bash
# Create VM
gcloud compute instances create ink-oracle-mainnet \
  --zone=us-east1-b \
  --machine-type=e2-micro \
  --image-family=ubuntu-2204-lts \
  --image-project=ubuntu-os-cloud

# Set up Node.js, PM2, code (same as Sepolia)
# Use ecosystem.config.cjs with mainnet configuration
```

### Step 6: Monitor Service

```bash
# Check PM2 status
pm2 status

# Tail logs
pm2 logs ink-oracle --lines 200

# Check for successful updates
pm2 logs ink-oracle --nostream | grep "Successfully updated"

# Verify on-chain updates
cast call $USDC_USD_FEED "latestRoundData()" --rpc-url $INK_MAINNET_RPC_URL
```

---

## Post-Deployment Checklist

- [x] All 8 contracts deployed successfully ✅ (2025-12-10)
- [x] Contract ownership set to backend wallet ✅ (0x9bC9...c97)
- [x] Backend service running on VM ✅ (ink-oracle-backend, PM2 online)
- [x] All 8 feeds updating prices successfully ✅ (Round 4+ reached)
- [x] Gas consumption monitored and acceptable ✅ (~49k gas/update, $0.06/update)
- [x] On-chain verification: prices are fresh (<5 min) ✅ (all <3min as of last check)
- [x] Document all contract addresses in repository ✅ (see above)
- [ ] Wallet balance sufficient (⚠️ CRITICAL: Only 0.0022 ETH remaining - ~3 days runway)
- [ ] Set up monitoring/alerting (recommended for wallet balance)

---

## Contract Parameters Summary

| Feed | Max Deviation | Min Delay | Update Threshold | Staleness |
|------|---------------|-----------|------------------|-----------|
| USDC/USD | 2% (200 bps) | 60s | 0.2% (20 bps) | 300s |
| USDT0/USD | 2% (200 bps) | 60s | 0.2% (20 bps) | 300s |
| USDG/USD | 2% (200 bps) | 60s | 0.2% (20 bps) | 300s |
| SOLVBTC/USD | 10% (1000 bps) | 60s | 0.5% (50 bps) | 300s |
| KBTC/USD | 10% (1000 bps) | 60s | 0.5% (50 bps) | 300s |
| WETH/USD | 10% (1000 bps) | 60s | 0.5% (50 bps) | 300s |
| WEETH/USD | 10% (1000 bps) | 60s | 0.5% (50 bps) | 300s |
| ezETH/USD | 10% (1000 bps) | 60s | 0.5% (50 bps) | 300s |

---

## Pyth Feed IDs Reference

```javascript
USDC_USD:    0xeaa020c61cc479712813461ce153894a96a6c00b21ed0cfc2798d1f9a9e9c94a
USDT0_USD:   0xcfc1303ea9f083b1b4f99e1369fb9d2611f3230d5ea33a6abf2f86071c089fdc
USDG_USD:    0xdaa58c6a3ce7d4b9c46c32a6e646012c17c4a2b24c08dd8c5e476118b855a7da
SOLVBTC_USD: 0xf253cf87dc7d5ed5aa14cba5a6e79aee8bcfaef885a0e1b807035a0bbecc36fa
KBTC_USD:    0xb04edaa5eba1fb048c18b727466681894f0ab21dd89643432af0277162dedb6d
WETH_USD:    0x9d4294bbcd1174d6f2003ec365831e64cc31d9f6f15a2b85399db8d5000960f6
WEETH_USD:   0x9ee4e7c60b940440a261eb54b6d8149c23b580ed7da3139f7f08f4ea29dad395
ezETH_USD:   0x06c217a791f5c4f988b36629af4cb88fad827b2485400a358f3b02886b54de92
```

---

## Troubleshooting

### Contract deployment fails
- Check wallet has sufficient balance
- Verify RPC URL is correct
- Ensure `OWNER_ADDRESS` is valid

### Backend service can't connect
- Verify `NETWORK=mainnet` in .env
- Check mainnet RPC URL is accessible
- Confirm feed addresses are correct

### No price updates
- Check backend wallet has gas funds
- Verify ownership was transferred
- Check price deviation meets threshold
- Review logs for errors

### High gas usage
- Current ~40k gas per update is expected
- Monitor total daily cost
- Adjust `UPDATE_INTERVAL_SECONDS` if needed
