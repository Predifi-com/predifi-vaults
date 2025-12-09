// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity ^0.8.0;

/// @title IPriceFeed
/// @notice Interface for custom price feed aggregator
/// @dev Minimal Chainlink-compatible interface for price fetching
interface IPriceFeed {
    /// @notice Returns the latest price data
    /// @return roundId The round ID (unused in our implementation)
    /// @return answer The price in 8 decimals
    /// @return startedAt Timestamp when the round started (unused)
    /// @return updatedAt Timestamp when the price was last updated
    /// @return answeredInRound The round ID (unused)
    function latestRoundData()
        external
        view
        returns (uint80 roundId, int256 answer, uint256 startedAt, uint256 updatedAt, uint80 answeredInRound);

    /// @notice Returns the number of decimals in the price feed
    /// @return decimals The number of decimals (always 8 for our feeds)
    function decimals() external view returns (uint8);
}
