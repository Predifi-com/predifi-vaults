// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity 0.8.21;

import "forge-std/Test.sol";
import "../src/custom-oracle/MorphoCustomOracle.sol";
import "../src/custom-oracle/MorphoCustomOracleFactory.sol";
import "../src/custom-oracle/PriceFeedAggregator.sol";
import "./mocks/MockPriceFeed.sol";
import "./helpers/Constants.sol";
import {console} from "forge-std/console.sol";

contract MorphoCustomOracleTest is Test {
    MockPriceFeed public wbtcFeed;
    MockPriceFeed public usdtFeed;
    MorphoCustomOracle public oracle;
    MorphoCustomOracleFactory public factory;

    function setUp() public {
        // Deploy mock feeds
        wbtcFeed = new MockPriceFeed();
        usdtFeed = new MockPriceFeed();
        
        // Set initial prices
        wbtcFeed.setPrice(30000 * 1e8); // $30,000
        usdtFeed.setPrice(1 * 1e8);     // $1

        // Deploy oracle
        oracle = new MorphoCustomOracle(
            vaultZero,
            1,
            wbtcFeed,
            IPriceFeed(address(0)),
            wbtcTokenDecimals,
            vaultZero,
            1,
            usdtFeed,
            IPriceFeed(address(0)),
            usdtTokenDecimals,
            oneMinute
        );

        // Deploy factory
        factory = new MorphoCustomOracleFactory();
    }

    function testInitialSetup() public view {
        assertTrue(address(oracle) != address(0), "Oracle not deployed");
        assertTrue(address(factory) != address(0), "Factory not deployed");
    }

    function testCustomOracleWbtcUsdt() public {
        oracle = new MorphoCustomOracle(
            vaultZero,
            1,
            wbtcFeed,
            IPriceFeed(address(0)),
            wbtcTokenDecimals,
            vaultZero,
            1,
            usdtFeed,
            IPriceFeed(address(0)),
            usdtTokenDecimals,
            oneHour
        );
        
        uint256 expectedPrice = (
            (uint256(30000 * 1e8))
                * 10 ** (36 + usdtTokenDecimals + 8 - wbtcTokenDecimals - 8)
        ) / uint256(1 * 1e8);
        
        assertEq(oracle.price(), expectedPrice, "Price calculation mismatch");
    }

    function testPriceFeedAgeValidation() public view {
        // This should work - price is current
        uint256 price = oracle.price();
        assertTrue(price > 0, "Price should be positive");
    }

    function testPriceFeedStalePrice() public {
        vm.warp(block.timestamp + oneMinute + 1);
        // This should revert due to stale price
        vm.expectRevert(bytes("stale price"));
        oracle.price();
    }

    function testZeroPriceHandling() public {
        // Set up price feeds with zero price
        wbtcFeed.setPrice(0);
        
        // Zero price should now be rejected (our mitigation)
        vm.expectRevert(bytes("zero answer"));
        oracle.price();
    }

    function testNegativePriceHandling() public {
        // Set up price feed with negative price
        wbtcFeed.setPrice(-100);
        
        // Negative price should be rejected
        vm.expectRevert(bytes("negative answer"));
        oracle.price();
    }

    function testUninitializedPriceFeed() public {
        // Deploy new feed that has never been set
        MockPriceFeed uninitializedFeed = new MockPriceFeed();
        
        MorphoCustomOracle oracleWithUninit = new MorphoCustomOracle(
            vaultZero,
            1,
            uninitializedFeed,
            IPriceFeed(address(0)),
            wbtcTokenDecimals,
            vaultZero,
            1,
            usdtFeed,
            IPriceFeed(address(0)),
            usdtTokenDecimals,
            oneHour
        );
        
        // Should revert with price not set
        vm.expectRevert(bytes("price not set"));
        oracleWithUninit.price();
    }

    function testFactoryCreateOracle() public {
        MorphoCustomOracle newOracle = factory.createMorphoCustomOracle(
            vaultZero,
            1,
            wbtcFeed,
            IPriceFeed(address(0)),
            wbtcTokenDecimals,
            vaultZero,
            1,
            usdtFeed,
            IPriceFeed(address(0)),
            usdtTokenDecimals,
            oneHour,
            bytes32(uint256(1))
        );
        
        assertTrue(address(newOracle) != address(0), "Oracle not created");
        assertTrue(factory.isMorphoCustomOracle(address(newOracle)), "Oracle not registered");
        
        // Verify oracle works
        uint256 price = newOracle.price();
        assertTrue(price > 0, "Price should be positive");
    }

    function testTwoFeeds() public {
        MockPriceFeed ethFeed = new MockPriceFeed();
        MockPriceFeed usdFeed = new MockPriceFeed();
        
        ethFeed.setPrice(2000 * 1e8);  // $2,000
        usdFeed.setPrice(1 * 1e8);     // $1
        
        oracle = new MorphoCustomOracle(
            vaultZero,
            1,
            wbtcFeed,
            ethFeed,
            wbtcTokenDecimals,
            vaultZero,
            1,
            usdtFeed,
            usdFeed,
            usdtTokenDecimals,
            oneHour
        );
        
        // Price should be (30000 * 2000) / (1 * 1) = 60,000,000
        uint256 price = oracle.price();
        assertTrue(price > 0, "Price should be positive");
    }
}
