// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity 0.8.21;

import "./interfaces/IPriceFeed.sol";
import "@openzeppelin/contracts/access/Ownable2Step.sol";

/// @title PriceFeedAggregator
/// @author Predifi
/// @notice Custom price feed that stores and returns prices with Chainlink-compatible interface
/// @dev This contract serves as a price feed for the MorphoCustomOracle
contract PriceFeedAggregator is IPriceFeed, Ownable2Step {
    /* STORAGE */
    
    int256 public latestAnswer;
    uint256 public latestTimestamp;
    uint80 public latestRound;

    /// @notice Maximum allowed deviation in basis points (10_000 = 100%) between consecutive prices
    uint256 public immutable maxBpsDelta;

    /// @notice Minimum time delay in seconds between price updates (0 to disable)
    uint256 public immutable minUpdateDelay;
    
    /* EVENTS */
    
    event PriceUpdated(uint80 indexed round, int256 price, uint256 timestamp);
    
    /* CONSTRUCTOR */
    
    constructor(address initialOwner, uint256 maxBpsDelta_, uint256 minUpdateDelay_) Ownable(initialOwner) {
        maxBpsDelta = maxBpsDelta_;
        minUpdateDelay = minUpdateDelay_;
        latestRound = 1;
    }
    
    /* EXTERNAL */
    
    /// @notice Updates the price feed with a new price
    /// @param newPrice The new price (must be positive)
    /// @dev Only callable by owner (backend cron job)
    function updatePrice(int256 newPrice) external onlyOwner {
        require(newPrice > 0, "Price must be positive");

        if (latestTimestamp != 0 && minUpdateDelay > 0) {
            require(block.timestamp - latestTimestamp >= minUpdateDelay, "update too frequent");
        }

        if (latestAnswer > 0 && maxBpsDelta > 0) {
            uint256 prev = uint256(latestAnswer);
            uint256 curr = uint256(newPrice);
            uint256 diff = curr > prev ? curr - prev : prev - curr;
            // diff / prev <= maxBpsDelta / 10_000  => diff * 10_000 <= prev * maxBpsDelta
            require(diff * 10_000 <= prev * maxBpsDelta, "deviation too high");
        }
        
        latestAnswer = newPrice;
        latestTimestamp = block.timestamp;
        latestRound++;
        
        emit PriceUpdated(latestRound, newPrice, block.timestamp);
    }
    
    /// @inheritdoc IPriceFeed
    function latestRoundData()
        external
        view
        override
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        )
    {
        return (
            latestRound,
            latestAnswer,
            latestTimestamp,
            latestTimestamp,
            latestRound
        );
    }
    
    /// @inheritdoc IPriceFeed
    function decimals() external pure override returns (uint8) {
        return 8; // All prices in 8 decimals (standard for crypto price feeds)
    }
}
