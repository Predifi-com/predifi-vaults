// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity ^0.8.0;

import {IERC4626} from "../../src/custom-oracle/interfaces/IERC4626.sol";

IERC4626 constant vaultZero = IERC4626(address(0));

// Token decimals
uint256 constant wbtcTokenDecimals = 8;
uint256 constant usdtTokenDecimals = 6;
uint256 constant ethTokenDecimals = 18;

// Time constants
uint256 constant oneHour = 3600;
uint256 constant oneMinute = 60;
