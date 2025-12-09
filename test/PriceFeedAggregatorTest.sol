// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity 0.8.21;

import "forge-std/Test.sol";
import "../src/custom-oracle/PriceFeedAggregator.sol";

contract PriceFeedAggregatorTest is Test {
    PriceFeedAggregator public feed;
    address public owner = address(this);
    address public nonOwner = address(0x1234);

    function setUp() public {
        // Deploy with 10% max deviation and 1 minute min delay
        feed = new PriceFeedAggregator(owner, 1000, 60);
    }

    function testInitialState() public view {
        assertEq(feed.decimals(), 8, "Decimals should be 8");
        assertEq(feed.maxBpsDelta(), 1000, "Max BPS delta mismatch");
        assertEq(feed.minUpdateDelay(), 60, "Min update delay mismatch");
    }

    function testUpdatePrice() public {
        feed.updatePrice(1000 * 1e8);
        
        (uint80 roundId, int256 answer, , uint256 updatedAt, uint80 answeredInRound) = feed.latestRoundData();
        
        assertEq(answer, 1000 * 1e8, "Price mismatch");
        assertEq(updatedAt, block.timestamp, "Timestamp mismatch");
        assertTrue(roundId > 1, "Round ID should increment");
        assertEq(roundId, answeredInRound, "Round IDs should match");
    }

    function testRejectZeroPrice() public {
        vm.expectRevert(bytes("Price must be positive"));
        feed.updatePrice(0);
    }

    function testRejectNegativePrice() public {
        vm.expectRevert(bytes("Price must be positive"));
        feed.updatePrice(-100);
    }

    function testOnlyOwnerCanUpdate() public {
        vm.prank(nonOwner);
        vm.expectRevert();
        feed.updatePrice(1000 * 1e8);
    }

    function testMinUpdateDelay() public {
        feed.updatePrice(1000 * 1e8);
        
        // Try to update immediately (should fail)
        vm.expectRevert(bytes("update too frequent"));
        feed.updatePrice(1001 * 1e8);
        
        // Advance time by 60 seconds
        vm.warp(block.timestamp + 60);
        
        // Should succeed now
        feed.updatePrice(1001 * 1e8);
        (,int256 answer,,, ) = feed.latestRoundData();
        assertEq(answer, 1001 * 1e8, "Price should update after delay");
    }

    function testMaxDeviationCheck() public {
        feed.updatePrice(1000 * 1e8);
        vm.warp(block.timestamp + 60);
        
        // Try to update with 11% increase (should fail with 10% limit)
        vm.expectRevert(bytes("deviation too high"));
        feed.updatePrice(1110 * 1e8);
        
        // 10% increase should succeed
        feed.updatePrice(1100 * 1e8);
        (,int256 answer,,, ) = feed.latestRoundData();
        assertEq(answer, 1100 * 1e8, "Price should update within deviation limit");
    }

    function testMaxDeviationBothDirections() public {
        feed.updatePrice(1000 * 1e8);
        vm.warp(block.timestamp + 60);
        
        // Try 11% decrease (should fail)
        vm.expectRevert(bytes("deviation too high"));
        feed.updatePrice(890 * 1e8);
        
        // 10% decrease should succeed
        feed.updatePrice(900 * 1e8);
        (,int256 answer,,, ) = feed.latestRoundData();
        assertEq(answer, 900 * 1e8, "Price should update within deviation limit");
    }

    function testNoDeviationLimitOnFirstUpdate() public {
        // First update can be any value
        feed.updatePrice(1000000 * 1e8);
        (,int256 answer,,, ) = feed.latestRoundData();
        assertEq(answer, 1000000 * 1e8, "First update should accept any price");
    }

    function testZeroDeviationLimitDisablesCheck() public {
        // Deploy with zero deviation limit (disables check)
        PriceFeedAggregator noLimitFeed = new PriceFeedAggregator(owner, 0, 60);
        
        noLimitFeed.updatePrice(1000 * 1e8);
        vm.warp(block.timestamp + 60);
        
        // Should allow any jump
        noLimitFeed.updatePrice(10000 * 1e8);
        (,int256 answer,,, ) = noLimitFeed.latestRoundData();
        assertEq(answer, 10000 * 1e8, "Zero limit should allow any deviation");
    }

    function testZeroMinDelayDisablesCheck() public {
        // Deploy with zero min delay (disables check)
        PriceFeedAggregator noDelayFeed = new PriceFeedAggregator(owner, 1000, 0);
        
        noDelayFeed.updatePrice(1000 * 1e8);
        
        // Should allow immediate update
        noDelayFeed.updatePrice(1100 * 1e8);
        (,int256 answer,,, ) = noDelayFeed.latestRoundData();
        assertEq(answer, 1100 * 1e8, "Zero delay should allow immediate updates");
    }
}
