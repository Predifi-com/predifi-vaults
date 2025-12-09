// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity ^0.8.0;

library CustomOracleErrorsLib {
    /// @notice Thrown when a price feed returns a negative answer
    string internal constant NEGATIVE_ANSWER = "negative answer";

    /// @notice Thrown when a price feed returns zero
    string internal constant ZERO_ANSWER = "zero answer";

    /// @notice Thrown when a price feed has never been set
    string internal constant PRICE_NOT_SET = "price not set";

    /// @notice Thrown when a price is older than the maximum allowed age
    string internal constant STALE_PRICE = "stale price";

    /// @notice Thrown when vault conversion sample is zero
    string internal constant VAULT_CONVERSION_SAMPLE_IS_ZERO = "vault conversion sample is zero";

    /// @notice Thrown when vault conversion sample is not one while vault address is zero
    string internal constant VAULT_CONVERSION_SAMPLE_IS_NOT_ONE = "vault conversion sample is not one";
}
