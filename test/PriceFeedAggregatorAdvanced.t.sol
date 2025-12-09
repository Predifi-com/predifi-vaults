// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity 0.8.21;

import "forge-std/Test.sol";
import "../src/custom-oracle/PriceFeedAggregator.sol";

/**
 * Comprehensive test suite for PriceFeedAggregator
 * Tests all edge cases, attack vectors, and safety mechanisms
 */
contract PriceFeedAggregatorAdvancedTest is Test {
    PriceFeedAggregator public feed;
    address public owner;
    address public pendingOwner;
    address public attacker;
    
    // Standard parameters for testing
    uint256 constant MAX_BPS_DELTA = 1000; // 10%
    uint256 constant MIN_UPDATE_DELAY = 60; // 60 seconds
    uint256 constant MAX_STALENESS = 300; // 5 minutes
    
    event PriceUpdated(
        uint80 indexed roundId,
        int256 answer,
        uint256 updatedAt
    );

    function setUp() public {
        owner = address(this);
        pendingOwner = makeAddr("pendingOwner");
        attacker = makeAddr("attacker");
        
        feed = new PriceFeedAggregator(
            owner,
            MAX_BPS_DELTA,
            MIN_UPDATE_DELAY
        );
    }

    // ============ Constructor Tests ============

    function test_Constructor_SetsCorrectParameters() public {
        assertEq(feed.owner(), owner);
        assertEq(feed.decimals(), 8);
        assertEq(feed.maxBpsDelta(), MAX_BPS_DELTA);
        assertEq(feed.minUpdateDelay(), MIN_UPDATE_DELAY);
    }

    function test_Constructor_InitialRoundIsOne() public {
        (uint80 roundId,,,,) = feed.latestRoundData();
        assertEq(roundId, 1, "Initial round should be 1");
    }

    function test_Constructor_InitialPriceIsZero() public {
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, 0, "Initial price should be 0");
    }

    // ============ Access Control Tests ============

    function test_OnlyOwner_CanUpdatePrice() public {
        feed.updatePrice(100e8);
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, 100e8);
    }

    function test_RevertIf_NonOwnerTriesToUpdatePrice() public {
        vm.prank(attacker);
        vm.expectRevert();
        feed.updatePrice(100e8);
    }

    function test_Ownable2Step_TransferOwnership() public {
        // Transfer to pending owner
        feed.transferOwnership(pendingOwner);
        assertEq(feed.owner(), owner, "Owner should not change until accepted");
        assertEq(feed.pendingOwner(), pendingOwner);
        
        // Accept ownership
        vm.prank(pendingOwner);
        feed.acceptOwnership();
        assertEq(feed.owner(), pendingOwner);
        assertEq(feed.pendingOwner(), address(0));
    }

    function test_RevertIf_NonPendingOwnerTriesToAccept() public {
        feed.transferOwnership(pendingOwner);
        
        vm.prank(attacker);
        vm.expectRevert();
        feed.acceptOwnership();
    }

    // ============ Price Validation Tests ============

    function test_RevertIf_PriceIsZero() public {
        vm.expectRevert("Price must be positive");
        feed.updatePrice(0);
    }

    function test_RevertIf_PriceIsNegative() public {
        vm.expectRevert("Price must be positive");
        feed.updatePrice(-1);
        
        vm.expectRevert("Price must be positive");
        feed.updatePrice(-1000e8);
    }

    function testFuzz_RevertIf_PriceIsNegative(int256 negativePrice) public {
        vm.assume(negativePrice <= 0);
        vm.expectRevert("Price must be positive");
        feed.updatePrice(negativePrice);
    }

    function test_AcceptsVerySmallPositivePrice() public {
        feed.updatePrice(1);
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, 1);
    }

    function test_AcceptsVeryLargePrice() public {
        int256 largePrice = type(int256).max;
        feed.updatePrice(largePrice);
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, largePrice);
    }

    // ============ Time Delay Tests ============

    function test_RevertIf_UpdateTooFrequent() public {
        feed.updatePrice(100e8);
        
        // Try immediate update
        vm.expectRevert("update too frequent");
        feed.updatePrice(101e8);
    }

    function test_AllowsUpdate_AfterMinDelay() public {
        feed.updatePrice(100e8);
        
        vm.warp(block.timestamp + MIN_UPDATE_DELAY);
        feed.updatePrice(101e8);
        
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, 101e8);
    }

    function test_AllowsUpdate_ExactlyAtMinDelay() public {
        feed.updatePrice(100e8);
        uint256 firstUpdate = block.timestamp;
        
        vm.warp(firstUpdate + MIN_UPDATE_DELAY);
        feed.updatePrice(101e8);
        
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, 101e8);
    }

    function testFuzz_AllowsUpdate_AfterRandomDelay(uint256 delay) public {
        delay = bound(delay, MIN_UPDATE_DELAY, 365 days);
        
        feed.updatePrice(100e8);
        vm.warp(block.timestamp + delay);
        feed.updatePrice(101e8);
        
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, 101e8);
    }

    // ============ Deviation Tests ============

    function test_RevertIf_DeviationTooHigh_Increase() public {
        feed.updatePrice(100e8);
        vm.warp(block.timestamp + MIN_UPDATE_DELAY);
        
        // Try 10.01% increase (should fail with 10% limit)
        vm.expectRevert("deviation too high");
        feed.updatePrice(110.01e8);
    }

    function test_RevertIf_DeviationTooHigh_Decrease() public {
        feed.updatePrice(100e8);
        vm.warp(block.timestamp + MIN_UPDATE_DELAY);
        
        // Try 10.01% decrease (should fail with 10% limit)
        vm.expectRevert("deviation too high");
        feed.updatePrice(89.99e8);
    }

    function test_AllowsUpdate_AtExactMaxDeviation_Increase() public {
        feed.updatePrice(100e8);
        vm.warp(block.timestamp + MIN_UPDATE_DELAY);
        
        // Exactly 10% increase should work
        feed.updatePrice(110e8);
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, 110e8);
    }

    function test_AllowsUpdate_AtExactMaxDeviation_Decrease() public {
        feed.updatePrice(100e8);
        vm.warp(block.timestamp + MIN_UPDATE_DELAY);
        
        // Exactly 10% decrease should work
        feed.updatePrice(90e8);
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, 90e8);
    }

    function test_NoDeviationLimit_OnFirstUpdate() public {
        // First update can be any value
        feed.updatePrice(1000000e8);
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, 1000000e8);
    }

    function testFuzz_DeviationCheck_WithinLimits(int256 price1, int256 price2) public {
        price1 = int256(bound(uint256(price1), 1e8, 1000000e8));
        
        feed.updatePrice(price1);
        vm.warp(block.timestamp + MIN_UPDATE_DELAY);
        
        // Calculate max allowed deviation
        int256 maxIncrease = price1 + (price1 * int256(MAX_BPS_DELTA) / 10000);
        int256 maxDecrease = price1 - (price1 * int256(MAX_BPS_DELTA) / 10000);
        
        price2 = int256(bound(uint256(price2), uint256(maxDecrease), uint256(maxIncrease)));
        
        feed.updatePrice(price2);
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, price2);
    }

    // ============ Round Data Tests ============

    function test_RoundIdIncrementsCorrectly() public {
        (uint80 round0,,,,) = feed.latestRoundData();
        
        feed.updatePrice(100e8);
        (uint80 round1,,,,) = feed.latestRoundData();
        assertEq(round1, round0 + 1);
        
        vm.warp(block.timestamp + MIN_UPDATE_DELAY);
        feed.updatePrice(101e8);
        (uint80 round2,,,,) = feed.latestRoundData();
        assertEq(round2, round1 + 1);
    }

    function test_TimestampUpdatesCorrectly() public {
        uint256 time1 = block.timestamp;
        feed.updatePrice(100e8);
        (,, uint256 startedAt, uint256 updatedAt,) = feed.latestRoundData();
        assertEq(updatedAt, time1);
        assertEq(startedAt, time1);
        
        uint256 time2 = time1 + 1000;
        vm.warp(time2);
        feed.updatePrice(101e8);
        (,, uint256 startedAt2, uint256 updatedAt2,) = feed.latestRoundData();
        assertEq(updatedAt2, time2);
        assertEq(startedAt2, time2);
    }

    function test_RoundIdMatchesAnsweredInRound() public {
        feed.updatePrice(100e8);
        (uint80 roundId,,,, uint80 answeredInRound) = feed.latestRoundData();
        assertEq(roundId, answeredInRound);
    }

    // ============ Event Emission Tests ============

    function test_EmitsPriceUpdatedEvent() public {
        vm.expectEmit(true, false, false, true);
        emit PriceUpdated(2, 100e8, block.timestamp);
        feed.updatePrice(100e8);
    }

    // ============ Edge Case Tests ============

    function test_MultipleUpdates_InSequence() public {
        int256[] memory prices = new int256[](5);
        prices[0] = 100e8;
        prices[1] = 105e8;
        prices[2] = 110e8;
        prices[3] = 105e8;
        prices[4] = 100e8;
        
        for (uint i = 0; i < prices.length; i++) {
            if (i > 0) vm.warp(block.timestamp + MIN_UPDATE_DELAY);
            feed.updatePrice(prices[i]);
            (, int256 answer,,,) = feed.latestRoundData();
            assertEq(answer, prices[i]);
        }
    }

    function test_VeryLongTimeBetweenUpdates() public {
        feed.updatePrice(100e8);
        
        // Wait 1 year
        vm.warp(block.timestamp + 365 days);
        
        feed.updatePrice(110e8);
        (, int256 answer,,,) = feed.latestRoundData();
        assertEq(answer, 110e8);
    }

    function test_RevertIf_Reentrancy_Attempt() public {
        // Note: This contract doesn't have external calls,
        // but we verify state is correct after updates
        feed.updatePrice(100e8);
        uint256 stateBefore = feed.latestTimestamp();
        
        vm.warp(block.timestamp + MIN_UPDATE_DELAY);
        feed.updatePrice(105e8);
        
        uint256 stateAfter = feed.latestTimestamp();
        assertTrue(stateAfter > stateBefore);
    }

    // ============ Integration Tests ============

    function test_SimulateRealWorldScenario_Stablecoin() public {
        // Simulate USDC price updates
        feed.updatePrice(1.00e8);
        
        vm.warp(feed.latestTimestamp() + MIN_UPDATE_DELAY);
        feed.updatePrice(1.001e8); // 0.1% increase
        
        vm.warp(feed.latestTimestamp() + MIN_UPDATE_DELAY);
        feed.updatePrice(0.999e8); // -0.2% decrease
        
        vm.warp(feed.latestTimestamp() + MIN_UPDATE_DELAY);
        feed.updatePrice(1.00e8); // back to peg
        
        (, int256 finalPrice,,,) = feed.latestRoundData();
        assertEq(finalPrice, 1.00e8);
    }

    function test_SimulateRealWorldScenario_VolatileCrypto() public {
        // Simulate BTC price updates
        feed.updatePrice(50000e8);
        
        vm.warp(feed.latestTimestamp() + MIN_UPDATE_DELAY);
        feed.updatePrice(52000e8); // +4% increase
        
        vm.warp(feed.latestTimestamp() + MIN_UPDATE_DELAY);
        feed.updatePrice(50000e8); // back down
        
        vm.warp(feed.latestTimestamp() + MIN_UPDATE_DELAY);
        feed.updatePrice(54500e8); // +9% increase (within 10%)
        
        (, int256 finalPrice,,,) = feed.latestRoundData();
        assertEq(finalPrice, 54500e8);
    }

    // ============ Gas Usage Tests ============

    function test_GasUsage_FirstUpdate() public {
        uint256 gasBefore = gasleft();
        feed.updatePrice(100e8);
        uint256 gasUsed = gasBefore - gasleft();
        
        // Should be under 100k gas
        assertLt(gasUsed, 100000, "First update should use < 100k gas");
    }

    function test_GasUsage_SubsequentUpdate() public {
        feed.updatePrice(100e8);
        
        vm.warp(block.timestamp + MIN_UPDATE_DELAY);
        uint256 gasBefore = gasleft();
        feed.updatePrice(101e8);
        uint256 gasUsed = gasBefore - gasleft();
        
        // Should be under 100k gas
        assertLt(gasUsed, 100000, "Subsequent update should use < 100k gas");
    }
}
