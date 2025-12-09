// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity 0.8.21;

import "morpho-blue/src/interfaces/IOracle.sol";
import "./interfaces/IPriceFeed.sol";
import "./interfaces/IERC4626.sol";
import "./libraries/CustomFeedLib.sol";
import "./libraries/CustomOracleErrorsLib.sol";
import "./libraries/VaultLib.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";

/// @title MorphoCustomOracle
/// @author Predifi (cloned from Pyth Morpho Wrapper)
/// @notice Morpho oracle implementation using custom price feeds
/// @dev Direct clone of MorphoPythOracle but uses IPriceFeed instead of Pyth
contract MorphoCustomOracle is IOracle {
    using Math for uint256;
    using VaultLib for IERC4626;
    using CustomFeedLib for IPriceFeed;

    /* IMMUTABLES */

    IERC4626 public immutable BASE_VAULT;
    uint256 public immutable BASE_VAULT_CONVERSION_SAMPLE;
    IERC4626 public immutable QUOTE_VAULT;
    uint256 public immutable QUOTE_VAULT_CONVERSION_SAMPLE;
    
    IPriceFeed public immutable BASE_FEED_1;
    IPriceFeed public immutable BASE_FEED_2;
    IPriceFeed public immutable QUOTE_FEED_1;
    IPriceFeed public immutable QUOTE_FEED_2;
    
    uint256 public immutable SCALE_FACTOR;
    uint256 public immutable PRICE_FEED_MAX_AGE;

    constructor(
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
        uint256 priceFeedMaxAge
    ) {
        require(
            address(baseVault) != address(0) || baseVaultConversionSample == 1,
            CustomOracleErrorsLib.VAULT_CONVERSION_SAMPLE_IS_NOT_ONE
        );
        require(
            address(quoteVault) != address(0) || quoteVaultConversionSample == 1,
            CustomOracleErrorsLib.VAULT_CONVERSION_SAMPLE_IS_NOT_ONE
        );
        require(baseVaultConversionSample != 0, CustomOracleErrorsLib.VAULT_CONVERSION_SAMPLE_IS_ZERO);
        require(quoteVaultConversionSample != 0, CustomOracleErrorsLib.VAULT_CONVERSION_SAMPLE_IS_ZERO);

        BASE_VAULT = baseVault;
        BASE_VAULT_CONVERSION_SAMPLE = baseVaultConversionSample;
        QUOTE_VAULT = quoteVault;
        QUOTE_VAULT_CONVERSION_SAMPLE = quoteVaultConversionSample;
        
        BASE_FEED_1 = baseFeed1;
        BASE_FEED_2 = baseFeed2;
        QUOTE_FEED_1 = quoteFeed1;
        QUOTE_FEED_2 = quoteFeed2;
        
        PRICE_FEED_MAX_AGE = priceFeedMaxAge;

        // Calculate SCALE_FACTOR exactly as Morpho/Pyth does
        SCALE_FACTOR = (
            10 ** (
                36 + quoteTokenDecimals
                + quoteFeed1.getDecimals()
                + quoteFeed2.getDecimals()
                - baseTokenDecimals
                - baseFeed1.getDecimals()
                - baseFeed2.getDecimals()
            ) * quoteVaultConversionSample
        ) / baseVaultConversionSample;
    }

    /// @inheritdoc IOracle
    function price() external view returns (uint256) {
        return SCALE_FACTOR.mulDiv(
            BASE_VAULT.getAssets(BASE_VAULT_CONVERSION_SAMPLE)
                * BASE_FEED_1.getPrice(PRICE_FEED_MAX_AGE)
                * BASE_FEED_2.getPrice(PRICE_FEED_MAX_AGE),
            QUOTE_VAULT.getAssets(QUOTE_VAULT_CONVERSION_SAMPLE)
                * QUOTE_FEED_1.getPrice(PRICE_FEED_MAX_AGE)
                * QUOTE_FEED_2.getPrice(PRICE_FEED_MAX_AGE)
        );
    }
}
