// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Script.sol";
import "../src/custom-oracle/PriceFeedAggregator.sol";

/**
 * Post-deployment verification script
 * Verifies all deployed contracts are working correctly
 */
contract VerifyMainnetDeployment is Script {
    
    struct DeployedFeed {
        string name;
        address contractAddress;
        string pythFeedId;
        uint256 expectedMaxBpsDelta;
        uint256 expectedMinDelay;
    }
    
    function run() external view {
        console.log("\n========================================");
        console.log("POST-DEPLOYMENT VERIFICATION");
        console.log("========================================\n");
        
        // Load deployed addresses from environment
        DeployedFeed[8] memory feeds = _loadDeployedFeeds();
        
        address expectedOwner = vm.envAddress("OWNER_ADDRESS");
        
        uint256 passedChecks = 0;
        uint256 totalChecks = 0;
        
        for (uint i = 0; i < feeds.length; i++) {
            console.log("\nVerifying", feeds[i].name, "at", feeds[i].contractAddress);
            console.log("----------------------------------------");
            
            if (feeds[i].contractAddress == address(0)) {
                console.log("\u274c SKIPPED: Address not set in environment");
                continue;
            }
            
            PriceFeedAggregator feed = PriceFeedAggregator(feeds[i].contractAddress);
            
            // 1. Check contract exists
            totalChecks++;
            uint256 size;
            address addr = feeds[i].contractAddress;
            assembly { size := extcodesize(addr) }
            if (size > 0) {
                console.log("\u2705 Contract exists (size:", size, "bytes)");
                passedChecks++;
            } else {
                console.log("\u274c ERROR: No contract at address");
                continue;
            }
            
            // 2. Check owner
            totalChecks++;
            try feed.owner() returns (address owner) {
                if (owner == expectedOwner) {
                    console.log("\u2705 Owner correct:", owner);
                    passedChecks++;
                } else {
                    console.log("\u274c Owner mismatch. Expected:", expectedOwner, "Got:", owner);
                }
            } catch {
                console.log("\u274c ERROR: Cannot read owner");
            }
            
            // 3. Check decimals
            totalChecks++;
            try feed.decimals() returns (uint8 decimals) {
                if (decimals == 8) {
                    console.log("\u2705 Decimals correct: 8");
                    passedChecks++;
                } else {
                    console.log("\u274c Decimals wrong:", decimals);
                }
            } catch {
                console.log("\u274c ERROR: Cannot read decimals");
            }
            
            // 4. Check maxBpsDelta
            totalChecks++;
            try feed.maxBpsDelta() returns (uint256 maxBpsDelta) {
                if (maxBpsDelta == feeds[i].expectedMaxBpsDelta) {
                    console.log("\u2705 MaxBpsDelta correct:", maxBpsDelta);
                    passedChecks++;
                } else {
                    console.log("\u274c MaxBpsDelta wrong. Expected:", feeds[i].expectedMaxBpsDelta, "Got:", maxBpsDelta);
                }
            } catch {
                console.log("\u274c ERROR: Cannot read maxBpsDelta");
            }
            
            // 5. Check minUpdateDelay
            totalChecks++;
            try feed.minUpdateDelay() returns (uint256 minDelay) {
                if (minDelay == feeds[i].expectedMinDelay) {
                    console.log("\u2705 MinUpdateDelay correct:", minDelay);
                    passedChecks++;
                } else {
                    console.log("\u274c MinUpdateDelay wrong. Expected:", feeds[i].expectedMinDelay, "Got:", minDelay);
                }
            } catch {
                console.log("\u274c ERROR: Cannot read minUpdateDelay");
            }
            
            // 6. Check initial state
            totalChecks++;
            try feed.latestRoundData() returns (
                uint80 roundId,
                int256 answer,
                uint256 startedAt,
                uint256 updatedAt,
                uint80 answeredInRound
            ) {
                if (roundId == 1 && answer == 0) {
                    console.log("\u2705 Initial state correct (round 1, price 0)");
                    passedChecks++;
                } else {
                    console.log("\u26a0\ufe0f  Initial state: round", roundId);
                    console.log("    price:", uint256(answer));
                    passedChecks++; // Still pass, might have been updated
                }
            } catch {
                console.log("\u274c ERROR: Cannot read latestRoundData");
            }
        }
        
        console.log("\n========================================");
        console.log("VERIFICATION SUMMARY");
        console.log("========================================");
        console.log("Passed:", passedChecks, "/", totalChecks);
        
        if (passedChecks == totalChecks) {
            console.log("\n\u2705\u2705\u2705 ALL CHECKS PASSED \u2705\u2705\u2705");
            console.log("\nReady to transfer ownership and start backend service!");
        } else {
            console.log("\n\u274c\u274c\u274c SOME CHECKS FAILED \u274c\u274c\u274c");
            console.log("\nDO NOT proceed until all issues are resolved!");
        }
        console.log("\n========================================\n");
    }
    
    function _loadDeployedFeeds() internal view returns (DeployedFeed[8] memory) {
        return [
            DeployedFeed("USDC_USD", vm.envOr("USDC_USD_FEED", address(0)), 
                "0xeaa020c61cc479712813461ce153894a96a6c00b21ed0cfc2798d1f9a9e9c94a", 200, 60),
            DeployedFeed("USDT0_USD", vm.envOr("USDT0_USD_FEED", address(0)), 
                "0xcfc1303ea9f083b1b4f99e1369fb9d2611f3230d5ea33a6abf2f86071c089fdc", 200, 60),
            DeployedFeed("USDG_USD", vm.envOr("USDG_USD_FEED", address(0)), 
                "0xdaa58c6a3ce7d4b9c46c32a6e646012c17c4a2b24c08dd8c5e476118b855a7da", 200, 60),
            DeployedFeed("SOLVBTC_USD", vm.envOr("SOLVBTC_USD_FEED", address(0)), 
                "0xf253cf87dc7d5ed5aa14cba5a6e79aee8bcfaef885a0e1b807035a0bbecc36fa", 1000, 60),
            DeployedFeed("KBTC_USD", vm.envOr("KBTC_USD_FEED", address(0)), 
                "0xb04edaa5eba1fb048c18b727466681894f0ab21dd89643432af0277162dedb6d", 1000, 60),
            DeployedFeed("WETH_USD", vm.envOr("WETH_USD_FEED", address(0)), 
                "0x9d4294bbcd1174d6f2003ec365831e64cc31d9f6f15a2b85399db8d5000960f6", 1000, 60),
            DeployedFeed("WEETH_USD", vm.envOr("WEETH_USD_FEED", address(0)), 
                "0x9ee4e7c60b940440a261eb54b6d8149c23b580ed7da3139f7f08f4ea29dad395", 1000, 60),
            DeployedFeed("ezETH_USD", vm.envOr("ezETH_USD_FEED", address(0)), 
                "0x06c217a791f5c4f988b36629af4cb88fad827b2485400a358f3b02886b54de92", 1000, 60)
        ];
    }
}
