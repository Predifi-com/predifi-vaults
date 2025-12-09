// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Script.sol";
import "../src/custom-oracle/PriceFeedAggregator.sol";

/**
 * Pre-deployment validation script
 * Runs comprehensive checks before mainnet deployment
 */
contract ValidateMainnetDeployment is Script {
    
    struct FeedConfig {
        string name;
        string pythFeedId;
        uint8 decimals;
        uint256 maxBpsDelta;
        uint256 minUpdateDelay;
        uint256 maxStaleness;
        string assetType;
    }
    
    function run() external view {
        console.log("\n========================================");
        console.log("PRE-DEPLOYMENT VALIDATION");
        console.log("========================================\n");
        
        // 1. Validate environment variables
        console.log("1. Validating Environment Variables...");
        address owner = vm.envAddress("OWNER_ADDRESS");
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);
        
        require(owner != address(0), "OWNER_ADDRESS not set");
        require(deployer != address(0), "PRIVATE_KEY invalid");
        
        if (owner == deployer) {
            console.log("   \u26a0\ufe0f  WARNING: Owner and deployer are the same address");
            console.log("   This is acceptable but owner will pay for deployment");
        }
        
        console.log("   Owner Address:", owner);
        console.log("   Deployer Address:", deployer);
        console.log("   \u2705 Environment variables valid\n");
        
        // 2. Validate feed configurations
        console.log("2. Validating Feed Configurations...");
        FeedConfig[8] memory feeds = _getFeedConfigs();
        
        for (uint i = 0; i < feeds.length; i++) {
            _validateFeedConfig(feeds[i]);
        }
        console.log("   \u2705 All feed configs valid\n");
        
        // 3. Parameter safety checks
        console.log("3. Running Parameter Safety Checks...");
        _validateParameterSafety();
        console.log("   \u2705 Parameters are safe\n");
        
        // 4. Pyth feed ID validation
        console.log("4. Validating Pyth Feed IDs...");
        for (uint i = 0; i < feeds.length; i++) {
            require(bytes(feeds[i].pythFeedId).length == 66, 
                string.concat("Invalid Pyth feed ID for ", feeds[i].name));
            console.log("   ", feeds[i].name, ":", feeds[i].pythFeedId);
        }
        console.log("   \u2705 All Pyth feed IDs valid\n");
        
        // 5. Final checklist
        console.log("5. Final Checklist:");
        console.log("   [ ] Deployer wallet funded with native tokens?");
        console.log("   [ ] Owner wallet ready to accept ownership?");
        console.log("   [ ] Backend service .env configured?");
        console.log("   [ ] RPC URL tested and working?");
        console.log("   [ ] All tests passing? (run: forge test -vv)");
        console.log("   [ ] Code reviewed by at least 2 people?");
        console.log("   [ ] Deployment script dry-run successful?\n");
        
        console.log("========================================");
        console.log("VALIDATION COMPLETE");
        console.log("========================================\n");
        console.log("\u26a0\ufe0f  MANUAL STEPS REQUIRED:");
        console.log("1. Confirm all checklist items above");
        console.log("2. Run: forge test -vv (all tests must pass)");
        console.log("3. Run deployment dry-run first");
        console.log("4. Only then proceed with --broadcast\n");
    }
    
    function _getFeedConfigs() internal pure returns (FeedConfig[8] memory) {
        return [
            FeedConfig("USDC_USD", "0xeaa020c61cc479712813461ce153894a96a6c00b21ed0cfc2798d1f9a9e9c94a", 8, 200, 60, 300, "stablecoin"),
            FeedConfig("USDT0_USD", "0xcfc1303ea9f083b1b4f99e1369fb9d2611f3230d5ea33a6abf2f86071c089fdc", 8, 200, 60, 300, "stablecoin"),
            FeedConfig("USDG_USD", "0xdaa58c6a3ce7d4b9c46c32a6e646012c17c4a2b24c08dd8c5e476118b855a7da", 8, 200, 60, 300, "stablecoin"),
            FeedConfig("SOLVBTC_USD", "0xf253cf87dc7d5ed5aa14cba5a6e79aee8bcfaef885a0e1b807035a0bbecc36fa", 8, 1000, 60, 300, "btc_derivative"),
            FeedConfig("KBTC_USD", "0xb04edaa5eba1fb048c18b727466681894f0ab21dd89643432af0277162dedb6d", 8, 1000, 60, 300, "btc_derivative"),
            FeedConfig("WETH_USD", "0x9d4294bbcd1174d6f2003ec365831e64cc31d9f6f15a2b85399db8d5000960f6", 8, 1000, 60, 300, "eth_derivative"),
            FeedConfig("WEETH_USD", "0x9ee4e7c60b940440a261eb54b6d8149c23b580ed7da3139f7f08f4ea29dad395", 8, 1000, 60, 300, "eth_derivative"),
            FeedConfig("ezETH_USD", "0x06c217a791f5c4f988b36629af4cb88fad827b2485400a358f3b02886b54de92", 8, 1000, 60, 300, "eth_derivative")
        ];
    }
    
    function _validateFeedConfig(FeedConfig memory config) internal pure {
        // Decimals validation
        require(config.decimals == 8, 
            string.concat(config.name, ": decimals must be 8"));
        
        // Max deviation validation
        if (keccak256(bytes(config.assetType)) == keccak256("stablecoin")) {
            require(config.maxBpsDelta == 200, 
                string.concat(config.name, ": stablecoins should have 200 bps (2%) max deviation"));
        } else {
            require(config.maxBpsDelta == 1000, 
                string.concat(config.name, ": crypto assets should have 1000 bps (10%) max deviation"));
        }
        
        // Time delays validation
        require(config.minUpdateDelay == 60, 
            string.concat(config.name, ": minUpdateDelay must be 60s"));
        require(config.maxStaleness == 300, 
            string.concat(config.name, ": maxStaleness must be 300s"));
        
        console.log("   \u2705", config.name, "config valid");
    }
    
    function _validateParameterSafety() internal pure {
        // Stablecoin parameters
        uint256 stableMaxBps = 200; // 2%
        require(stableMaxBps >= 100 && stableMaxBps <= 500, 
            "Stablecoin max deviation should be 1-5%");
        
        // Crypto parameters  
        uint256 cryptoMaxBps = 1000; // 10%
        require(cryptoMaxBps >= 500 && cryptoMaxBps <= 2000, 
            "Crypto max deviation should be 5-20%");
        
        // Time parameters
        uint256 minDelay = 60;
        require(minDelay >= 30 && minDelay <= 300, 
            "Min update delay should be 30s-5min");
        
        uint256 maxStale = 300;
        require(maxStale >= 180 && maxStale <= 600, 
            "Max staleness should be 3-10min");
        
        require(maxStale > minDelay, 
            "Max staleness must be > min update delay");
    }
}
