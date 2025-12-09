// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Script.sol";
import "../src/custom-oracle/PriceFeedAggregator.sol";

contract DeployMainnetOracles is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address owner = vm.envAddress("OWNER_ADDRESS");
        
        vm.startBroadcast(deployerPrivateKey);

        console.log("Deploying Ink Mainnet Oracle Contracts...");
        console.log("Owner:", owner);
        console.log("Deployer:", vm.addr(deployerPrivateKey));

        // ===== STABLECOINS =====
        
        // 1. USDC/USD
        PriceFeedAggregator usdcFeed = new PriceFeedAggregator(
            owner,
            200,            // maxBpsDelta (2%)
            60              // minUpdateDelay (60s)
        );
        console.log("USDC_USD Feed deployed at:", address(usdcFeed));
        
        // 2. USDT0/USD
        PriceFeedAggregator usdt0Feed = new PriceFeedAggregator(
            owner,
            200,            // maxBpsDelta (2%)
            60              // minUpdateDelay (60s)
        );
        console.log("USDT0_USD Feed deployed at:", address(usdt0Feed));
        
        // 3. USDG/USD
        PriceFeedAggregator usdgFeed = new PriceFeedAggregator(
            owner,
            200,            // maxBpsDelta (2%)
            60              // minUpdateDelay (60s)
        );
        console.log("USDG_USD Feed deployed at:", address(usdgFeed));
        
        // ===== BTC DERIVATIVES =====
        
        // 4. SOLVBTC/USD
        PriceFeedAggregator solvBtcFeed = new PriceFeedAggregator(
            owner,
            1000,           // maxBpsDelta (10%)
            60              // minUpdateDelay (60s)
        );
        console.log("SOLVBTC_USD Feed deployed at:", address(solvBtcFeed));
        
        // 5. KBTC/USD
        PriceFeedAggregator kbtcFeed = new PriceFeedAggregator(
            owner,
            1000,           // maxBpsDelta (10%)
            60              // minUpdateDelay (60s)
        );
        console.log("KBTC_USD Feed deployed at:", address(kbtcFeed));
        
        // ===== ETH DERIVATIVES =====
        
        // 6. WETH/USD
        PriceFeedAggregator wethFeed = new PriceFeedAggregator(
            owner,
            1000,           // maxBpsDelta (10%)
            60              // minUpdateDelay (60s)
        );
        console.log("WETH_USD Feed deployed at:", address(wethFeed));
        
        // 7. WEETH/USD
        PriceFeedAggregator weethFeed = new PriceFeedAggregator(
            owner,
            1000,           // maxBpsDelta (10%)
            60              // minUpdateDelay (60s)
        );
        console.log("WEETH_USD Feed deployed at:", address(weethFeed));
        
        // 8. ezETH/USD
        PriceFeedAggregator ezEthFeed = new PriceFeedAggregator(
            owner,
            1000,           // maxBpsDelta (10%)
            60              // minUpdateDelay (60s)
        );
        console.log("ezETH_USD Feed deployed at:", address(ezEthFeed));        vm.stopBroadcast();

        console.log("\n=== DEPLOYMENT SUMMARY ===");
        console.log("USDC_USD:", address(usdcFeed));
        console.log("USDT0_USD:", address(usdt0Feed));
        console.log("USDG_USD:", address(usdgFeed));
        console.log("SOLVBTC_USD:", address(solvBtcFeed));
        console.log("KBTC_USD:", address(kbtcFeed));
        console.log("WETH_USD:", address(wethFeed));
        console.log("WEETH_USD:", address(weethFeed));
        console.log("ezETH_USD:", address(ezEthFeed));
    }
}
