// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity 0.8.21;

import "../../src/custom-oracle/interfaces/IPriceFeed.sol";

/// @title MockPriceFeed
/// @notice Mock price feed for testing
contract MockPriceFeed is IPriceFeed {
    int256 private _answer;
    uint256 private _updatedAt;
    uint80 private _roundId;
    
    constructor() {
        _roundId = 1;
    }
    
    function setPrice(int256 answer) external {
        _answer = answer;
        _updatedAt = block.timestamp;
        _roundId++;
    }
    
    function setPriceWithTimestamp(int256 answer, uint256 timestamp) external {
        _answer = answer;
        _updatedAt = timestamp;
        _roundId++;
    }
    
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
        return (_roundId, _answer, _updatedAt, _updatedAt, _roundId);
    }
    
    function decimals() external pure override returns (uint8) {
        return 8;
    }
}
