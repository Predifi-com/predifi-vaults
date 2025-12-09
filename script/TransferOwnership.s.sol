// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity 0.8.21;

import "forge-std/Script.sol";
import "../src/custom-oracle/PriceFeedAggregator.sol";

/// @title TransferOwnership
/// @notice Transfer ownership of PriceFeedAggregator contracts to backend wallet
contract TransferOwnership is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        // Backend wallet address (oracle updater)
        address newOwner = 0x6776c1b6e71b989A711B0862A814281e2F043bCB;
        
        // Contract addresses
        address[] memory contracts = new address[](4);
        contracts[0] = 0xb489D871591fFeD7Bfb5689FDc9000d184e4B7d7; // WBTC_USD
        contracts[1] = 0xC8eE3d129F48991dc8368366DdED99d02D93Ae46; // ETH_USD
        contracts[2] = 0xdaB3DC2831B9b9f8b58D14037d72536d166EeEEe; // USDT_USD
        contracts[3] = 0x7dF6cD10FeD0B415ED5FDC32D81D94661f2dd421; // USDC_USD
        
        string[] memory names = new string[](4);
        names[0] = "WBTC_USD";
        names[1] = "ETH_USD";
        names[2] = "USDT_USD";
        names[3] = "USDC_USD";
        
        vm.startBroadcast(deployerPrivateKey);
        
        for (uint256 i = 0; i < contracts.length; i++) {
            PriceFeedAggregator feed = PriceFeedAggregator(contracts[i]);
            address currentOwner = feed.owner();
            
            console.log("Transferring ownership of", names[i]);
            console.log("  From:", currentOwner);
            console.log("  To:", newOwner);
            feed.transferOwnership(newOwner);
        }
        
        vm.stopBroadcast();
        
        console.log("\n=== Ownership Transfer Initiated ===");
        console.log("New owner must call acceptOwnership() on each contract to complete transfer");
    }
}
