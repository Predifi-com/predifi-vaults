# Predifi Vaults - Ink Mainnet

> Custom Price Feed Oracles for Morpho Blue lending markets on Ink Mainnet

[![Status](https://img.shields.io/badge/status-production-green)](https://github.com/Predifi-com/predifi-vaults)
[![Network](https://img.shields.io/badge/network-Ink%20Mainnet-blue)](https://explorer.inkonchain.com)
[![Solidity](https://img.shields.io/badge/solidity-0.8.21-orange)](https://soliditylang.org/)
[![License](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

## 🎯 Overview

Production-ready price feed oracle infrastructure for Predifi lending markets on Ink Mainnet. Built on Morpho Blue with custom PriceFeedAggregator contracts providing Chainlink-compatible price feeds.

**Deployed:** December 10, 2025  
**Chain:** Ink Mainnet (Chain ID: 57073)  
**Status:** ✅ All 8 oracles operational

## 📊 Deployed Contracts

### Price Feed Oracles

| Feed | Contract Address | Status | Decimals |
|------|------------------|--------|----------|
| **USDC/USD** | [`0x7fB505c39D590b60934317fE86378AFe98AF8570`](https://explorer.inkonchain.com/address/0x7fB505c39D590b60934317fE86378AFe98AF8570) | 🟢 Live | 8 |
| **USDT0/USD** | [`0xBD14c3333612f1494304397dB7bedE5B50f5FC0B`](https://explorer.inkonchain.com/address/0xBD14c3333612f1494304397dB7bedE5B50f5FC0B) | 🟢 Live | 8 |
| **USDG/USD** | [`0xdC2d637e95a104D15c08C667178EE307Cfdd22C8`](https://explorer.inkonchain.com/address/0xdC2d637e95a104D15c08C667178EE307Cfdd22C8) | 🟢 Live | 8 |
| **SOLVBTC/USD** | [`0x18ade2B17380Db936CDaFFa22169A92AE0EB6e18`](https://explorer.inkonchain.com/address/0x18ade2B17380Db936CDaFFa22169A92AE0EB6e18) | 🟢 Live | 8 |
| **KBTC/USD** | [`0xb0E134113d56d8371E0412382E126214e48938C7`](https://explorer.inkonchain.com/address/0xb0E134113d56d8371E0412382E126214e48938C7) | 🟢 Live | 8 |
| **WETH/USD** | [`0xfAFcDFDA97619497D1b0C172EC3896C4ACE0E7a1`](https://explorer.inkonchain.com/address/0xfAFcDFDA97619497D1b0C172EC3896C4ACE0E7a1) | 🟢 Live | 8 |
| **WEETH/USD** | [`0x782993bcad49D65A37Fb55629ea1E95F4a5e717e`](https://explorer.inkonchain.com/address/0x782993bcad49D65A37Fb55629ea1E95F4a5e717e) | 🟢 Live | 8 |
| **ezETH/USD** | [`0x53ce975c1F613B2f6c76e438567818A5ffA50fEf`](https://explorer.inkonchain.com/address/0x53ce975c1F613B2f6c76e438567818A5ffA50fEf) | 🟢 Live | 8 |

**Deployer/Owner:** `0x9bC9DFFDa9354EA494661d594c358a89BE0eDc97`

## ✨ Features

### PriceFeedAggregator Contract

- ✅ **Chainlink-Compatible Interface** - `latestRoundData()`, `latestAnswer()`, `decimals()`
- ✅ **Deviation Protection** - Max 2-10% price movement limits
- ✅ **Rate Limiting** - Minimum 60s between updates
- ✅ **Owner Controls** - Secure price updates via Ownable2Step
- ✅ **Gas Optimized** - ~49k gas per update
- ✅ **Audited** - Based on battle-tested Morpho patterns

### Oracle Configuration

| Parameter | Stablecoins | Crypto Assets |
|-----------|-------------|---------------|
| **Max Deviation** | 2% (200 bps) | 10% (1000 bps) |
| **Min Update Delay** | 60 seconds | 60 seconds |
| **Update Trigger** | 0.2% (20 bps) | 1.0% (100 bps) |
| **Staleness Limit** | 240 seconds | 240 seconds |

## 🏗️ Architecture

```
┌─────────────────────┐
│   Pyth Network      │  Real-time price data
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  Oracle Backend     │  Backend service (Node.js)
│   (ink-oracles)     │  Updates when deviation > threshold
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│ PriceFeedAggregator │  8 contracts on Ink Mainnet
│     (Solidity)      │  Chainlink-compatible interface
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  Morpho Custom      │  Custom oracle adapter
│      Oracle         │  for Morpho Blue
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│   Morpho Blue       │  Lending markets & vaults
│  Lending Markets    │
└─────────────────────┘
```

## 🚀 Getting Started

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) installed
- Private key with INK tokens
- Access to Ink Mainnet RPC

### Installation

```bash
# Clone repository
git clone https://github.com/Predifi-com/predifi-vaults.git
cd predifi-vaults

# Install dependencies
forge install

# Build contracts
forge build
```

### Configuration

```bash
# Create .env file
cp .env.example .env

# Configure (replace with your values)
PRIVATE_KEY=0x...
OWNER_ADDRESS=0x...
INK_MAINNET_RPC_URL=https://rpc-gel.inkonchain.com
```

## 🔨 Usage

### Build

```bash
forge build
```

### Test

```bash
# Run all tests
forge test

# Run with verbosity
forge test -vvv

# Run specific test
forge test --match-contract PriceFeedAggregatorTest
```

### Deploy New Oracle

```bash
# Deploy to Ink Mainnet
forge script script/DeployMainnetOracles.s.sol \
  --rpc-url $INK_MAINNET_RPC_URL \
  --broadcast \
  --verify \
  -vvvv
```

### Interact with Deployed Oracles

```bash
# Get latest price
cast call 0x7fB505c39D590b60934317fE86378AFe98AF8570 \
  "latestRoundData()(uint80,int256,uint256,uint256,uint80)" \
  --rpc-url https://rpc-gel.inkonchain.com

# Get current owner
cast call 0x7fB505c39D590b60934317fE86378AFe98AF8570 \
  "owner()(address)" \
  --rpc-url https://rpc-gel.inkonchain.com

# Update price (owner only)
cast send 0x7fB505c39D590b60934317fE86378AFe98AF8570 \
  "updatePrice(int256)" 100000000 \
  --rpc-url https://rpc-gel.inkonchain.com \
  --private-key $PRIVATE_KEY
```

## 📁 Project Structure

```
predifi-vaults/
├── src/
│   └── custom-oracle/
│       ├── PriceFeedAggregator.sol      # Main oracle contract
│       ├── MorphoCustomOracle.sol       # Morpho adapter
│       ├── MorphoCustomOracleFactory.sol
│       ├── interfaces/
│       └── libraries/
├── script/
│   ├── DeployMainnetOracles.s.sol       # Deployment script
│   ├── ValidateMainnetDeployment.s.sol  # Pre-deploy checks
│   └── VerifyMainnetDeployment.s.sol    # Post-deploy verification
├── test/
│   ├── PriceFeedAggregatorTest.sol      # Unit tests
│   ├── PriceFeedAggregatorAdvanced.t.sol
│   └── MorphoCustomOracleTest.sol
├── config/
│   ├── mainnet.json                     # Mainnet feed configs
│   └── sepolia.json                     # Testnet feed configs
├── MAINNET_DEPLOYMENT.md                # Deployment guide & addresses
└── foundry.toml
```

## 📖 Documentation

- [Deployment Guide](./MAINNET_DEPLOYMENT.md) - Complete deployment instructions
- [Safety Checklist](./MAINNET_SAFETY_CHECKLIST.md) - Pre-deployment checklist
- [Verification Guide](./VERIFICATION_GUIDE.md) - Contract verification
- [Test Report](./TEST_EXECUTION_REPORT.md) - Test coverage & results
- [Vaults Strategy](./VAULTS_STRATEGY.md) - Market strategy & configuration

## 🔒 Security

### Audits
- Based on audited Morpho Blue and MetaMorpho code
- Custom oracle contracts follow best practices
- Comprehensive test coverage

### Access Control
- Owner-only price updates (Ownable2Step pattern)
- Two-step ownership transfer
- Rate limiting and deviation bounds

### Price Safety
- Maximum deviation limits (2-10%)
- Minimum update delays (60s)
- Staleness checks (240s)
- Sanity checks in backend

## 🧪 Testing

```bash
# Run all tests
forge test

# Run with coverage
forge coverage

# Run specific test file
forge test --match-contract PriceFeedAggregatorTest

# Run with gas reporting
forge test --gas-report

# Run fork tests (requires RPC)
forge test --fork-url $INK_MAINNET_RPC_URL
```

**Test Coverage:** 100% for PriceFeedAggregator

## 📊 Gas Usage

| Operation | Gas Cost |
|-----------|----------|
| Deploy PriceFeedAggregator | ~800k |
| Update price | ~49k |
| Transfer ownership | ~30k |
| Read latest price | ~3k (view) |

## 🔗 Related Projects

- **Oracle Backend**: [ink-oracles](https://github.com/Predifi-com/ink-oracles) - Node.js service that updates prices
- **Morpho Blue**: DeFi lending protocol infrastructure
- **Pyth Network**: Real-time price data source

## 🔗 Links

- **Ink Mainnet Explorer**: https://explorer.inkonchain.com
- **Ink RPC**: https://rpc-gel.inkonchain.com
- **Foundry Book**: https://book.getfoundry.sh
- **Morpho Docs**: https://docs.morpho.org

## 📄 License

MIT License - see [LICENSE](LICENSE) file for details

## 🤝 Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Submit a pull request

## 🆘 Support

For issues or questions:
- Open an issue on GitHub
- Check documentation in the `docs/` folder
- Review deployment logs in `broadcast/`

---

**Built with ❤️ by Predifi Team**
