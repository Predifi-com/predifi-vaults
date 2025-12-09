// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity 0.8.21;

import "forge-std/Script.sol";
import "../src/custom-oracle/PriceFeedAggregator.sol";
import "../src/custom-oracle/MorphoCustomOracleFactory.sol";
import "../src/custom-oracle/MorphoCustomOracle.sol";
import "../src/custom-oracle/interfaces/IERC4626.sol";

/// @title DeployOracles
/// @notice Deployment script for Sepolia testnet
/// @dev Run with: forge script script/DeployOracles.s.sol:DeployOracles --rpc-url $SEPOLIA_RPC_URL --broadcast --verify -vvvv
contract DeployOracles is Script {
    // Deployment configuration
    struct FeedConfig {
        string name;
        uint256 maxBpsDelta;      // Max price deviation in basis points (e.g., 1000 = 10%)
        uint256 minUpdateDelay;   // Min seconds between updates (e.g., 60 = 1 minute)
    }

    struct OracleConfig {
        string name;
        string baseFeed1Name;
        string baseFeed2Name;     // Use "NONE" for zero address
        uint256 baseTokenDecimals;
        string quoteFeed1Name;
        string quoteFeed2Name;    // Use "NONE" for zero address
        uint256 quoteTokenDecimals;
        uint256 priceFeedMaxAge;  // Max staleness in seconds
    }

    // Deployed contract addresses
    mapping(string => address) public feeds;
    address public factory;

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("Deploying from:", deployer);
        console.log("Chain ID:", block.chainid);

        vm.startBroadcast(deployerPrivateKey);

        // Step 1: Deploy price feed aggregators
        deployPriceFeeds(deployer);

        // Step 2: Deploy factory
        factory = address(new MorphoCustomOracleFactory());
        console.log("MorphoCustomOracleFactory deployed at:", factory);

        // Step 3: Deploy sample oracles
        deploySampleOracles();

        vm.stopBroadcast();

        // Step 4: Log all deployments
        logDeploymentSummary();
    }

    function deployPriceFeeds(address owner) internal {
        FeedConfig[] memory feedConfigs = new FeedConfig[](4);
        
        // Configure feeds: name, maxBpsDelta (bps), minUpdateDelay (seconds)
        feedConfigs[0] = FeedConfig("WBTC_USD", 1000, 60);  // 10% max deviation, 1 min delay
        feedConfigs[1] = FeedConfig("ETH_USD", 1000, 60);   // 10% max deviation, 1 min delay
        feedConfigs[2] = FeedConfig("USDT_USD", 200, 60);   // 2% max deviation, 1 min delay (stablecoin)
        feedConfigs[3] = FeedConfig("USDC_USD", 200, 60);   // 2% max deviation, 1 min delay (stablecoin)

        for (uint256 i = 0; i < feedConfigs.length; i++) {
            PriceFeedAggregator feed = new PriceFeedAggregator(
                owner,
                feedConfigs[i].maxBpsDelta,
                feedConfigs[i].minUpdateDelay
            );
            feeds[feedConfigs[i].name] = address(feed);
            console.log(
                string.concat(feedConfigs[i].name, " PriceFeedAggregator deployed at:"),
                address(feed)
            );
        }
    }

    function deploySampleOracles() internal {
        // Oracle 1: WBTC/USDT (single feed each side)
        deployOracle(
            "WBTC_USDT",
            "WBTC_USD",
            "NONE",
            8,  // WBTC decimals
            "USDT_USD",
            "NONE",
            6,  // USDT decimals
            300 // 5 minutes staleness
        );

        // Oracle 2: ETH/USDC (single feed each side)
        deployOracle(
            "ETH_USDC",
            "ETH_USD",
            "NONE",
            18, // ETH decimals
            "USDC_USD",
            "NONE",
            6,  // USDC decimals
            300 // 5 minutes staleness
        );

        // Oracle 3: WBTC/ETH (direct ratio)
        deployOracle(
            "WBTC_ETH",
            "WBTC_USD",
            "NONE",
            8,  // WBTC decimals
            "ETH_USD",
            "NONE",
            18, // ETH decimals
            300 // 5 minutes staleness
        );
    }

    function deployOracle(
        string memory name,
        string memory baseFeed1Name,
        string memory baseFeed2Name,
        uint256 baseTokenDecimals,
        string memory quoteFeed1Name,
        string memory quoteFeed2Name,
        uint256 quoteTokenDecimals,
        uint256 priceFeedMaxAge
    ) internal {
        IPriceFeed baseFeed1 = IPriceFeed(feeds[baseFeed1Name]);
        IPriceFeed baseFeed2 = _resolveFeed(baseFeed2Name);
        IPriceFeed quoteFeed1 = IPriceFeed(feeds[quoteFeed1Name]);
        IPriceFeed quoteFeed2 = _resolveFeed(quoteFeed2Name);

        MorphoCustomOracle oracle = MorphoCustomOracleFactory(factory).createMorphoCustomOracle(
            IERC4626(address(0)), // No vault
            1,
            baseFeed1,
            baseFeed2,
            baseTokenDecimals,
            IERC4626(address(0)), // No vault
            1,
            quoteFeed1,
            quoteFeed2,
            quoteTokenDecimals,
            priceFeedMaxAge,
            keccak256(abi.encodePacked(name, block.timestamp))
        );

        console.log(string.concat(name, " Oracle deployed at:"), address(oracle));
    }

    function _resolveFeed(string memory feedName) internal view returns (IPriceFeed) {
        if (keccak256(bytes(feedName)) == keccak256(bytes("NONE"))) {
            return IPriceFeed(address(0));
        }
        return IPriceFeed(feeds[feedName]);
    }

    function logDeploymentSummary() internal view {
        console.log("\n=== DEPLOYMENT SUMMARY ===");
        console.log("Factory:", factory);
        console.log("\nPrice Feeds:");
        console.log("WBTC_USD:", feeds["WBTC_USD"]);
        console.log("ETH_USD:", feeds["ETH_USD"]);
        console.log("USDT_USD:", feeds["USDT_USD"]);
        console.log("USDC_USD:", feeds["USDC_USD"]);
        console.log("\nSave these addresses for backend configuration");
    }
}
