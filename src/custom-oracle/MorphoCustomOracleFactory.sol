// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity 0.8.21;

import "./MorphoCustomOracle.sol";
import "./interfaces/IPriceFeed.sol";
import "./interfaces/IERC4626.sol";

/// @title MorphoCustomOracleFactory
/// @author Predifi (cloned from Pyth Morpho Wrapper)
/// @notice Factory for deploying MorphoCustomOracle instances
/// @dev Permissionless factory following Morpho's oracle deployment pattern
contract MorphoCustomOracleFactory {
    /* EVENTS */
    
    event CreateMorphoCustomOracle(address indexed caller, address indexed oracle);

    /* STORAGE */
    
    mapping(address => bool) public isMorphoCustomOracle;

    /* EXTERNAL */

    function createMorphoCustomOracle(
        IERC4626 baseVault,
        uint256 baseVaultConversionSample,
        IPriceFeed baseFeed1,
        IPriceFeed baseFeed2,
        uint256 baseTokenDecimals,
        IERC4626 quoteVault,
        uint256 quoteVaultConversionSample,
        IPriceFeed quoteFeed1,
        IPriceFeed quoteFeed2,
        uint256 quoteTokenDecimals,
        uint256 priceFeedMaxAge,
        bytes32 salt
    ) external returns (MorphoCustomOracle oracle) {
        oracle = new MorphoCustomOracle{salt: salt}(
            baseVault,
            baseVaultConversionSample,
            baseFeed1,
            baseFeed2,
            baseTokenDecimals,
            quoteVault,
            quoteVaultConversionSample,
            quoteFeed1,
            quoteFeed2,
            quoteTokenDecimals,
            priceFeedMaxAge
        );

        isMorphoCustomOracle[address(oracle)] = true;

        emit CreateMorphoCustomOracle(msg.sender, address(oracle));
    }
}
