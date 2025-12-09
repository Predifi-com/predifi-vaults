// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity ^0.8.0;

import {IPriceFeed} from "../interfaces/IPriceFeed.sol";
import {CustomOracleErrorsLib} from "./CustomOracleErrorsLib.sol";

/// @title CustomFeedLib
/// @notice Library for interacting with custom price feeds
/// @dev Provides functions to fetch prices with staleness checks
library CustomFeedLib {
    /// @notice Returns the price of a custom price feed with staleness check
    /// @param feed The price feed contract
    /// @param maxAge Maximum acceptable price age in seconds
    /// @return price The current price (always positive)
    /// @dev When `feed` is address(0), returns 1 (useful for hardcoding asset prices)
    /// @dev Reverts if price is negative or older than maxAge
    function getPrice(IPriceFeed feed, uint256 maxAge) internal view returns (uint256 price) {
        if (address(feed) == address(0)) return 1;

        (, int256 answer,, uint256 updatedAt,) = feed.latestRoundData();

        require(updatedAt != 0, CustomOracleErrorsLib.PRICE_NOT_SET);
        
        require(answer >= 0, CustomOracleErrorsLib.NEGATIVE_ANSWER);
        require(answer > 0, CustomOracleErrorsLib.ZERO_ANSWER);
        require(block.timestamp - updatedAt <= maxAge, CustomOracleErrorsLib.STALE_PRICE);

        return uint256(answer);
    }

    /// @notice Returns the number of decimals for a price feed
    /// @param feed The price feed contract
    /// @return decimals The number of decimal places
    /// @dev When `feed` is address(0), returns 0
    function getDecimals(IPriceFeed feed) internal view returns (uint256 decimals) {
        if (address(feed) == address(0)) return 0;
        
        return feed.decimals();
    }
}
