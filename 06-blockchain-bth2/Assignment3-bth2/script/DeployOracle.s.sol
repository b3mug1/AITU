// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/PriceFeedConsumer.sol";
import "../src/PriceDependentVault.sol";

/// @notice Deploy Chainlink oracle contracts to an L2 testnet.
///
///  Environment variables required:
///    PRIVATE_KEY          – deployer private key (0x-prefixed)
///    ETH_USD_FEED         – Chainlink ETH/USD aggregator address for chosen network
///                           Arbitrum Sepolia: 0xd30e2101a97dcbAeBCBC04F14C3f624E67A35165
///                           Optimism Sepolia: 0x61Ec26aA57019C486B10502285c5A3D4A4750AD7
///                           Base Sepolia:     0x4aDC67696bA383F43DD60A9e78F2C97Fbbfc7cb1
///    WITHDRAWAL_THRESHOLD – Minimum ETH/USD price (8 decimals) to allow vault withdrawals
///                           Default: 200000000000 (= $2,000.00)
///
///  Usage (Base Sepolia):
///    forge script script/DeployOracle.s.sol \
///      --rpc-url base_sepolia \
///      --broadcast \
///      --verify \
///      -vvvv
contract DeployOracle is Script {
    function run() external {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer    = vm.addr(deployerKey);

        // Default to Arbitrum Sepolia ETH/USD feed if not set
        address ethUsdFeed = vm.envOr(
            "ETH_USD_FEED",
            address(0xd30e2101a97dcbAeBCBC04F14C3f624E67A35165)
        );
        int256 withdrawalThreshold = int256(
            vm.envOr("WITHDRAWAL_THRESHOLD", uint256(2_000e8))
        );

        vm.startBroadcast(deployerKey);

        // ── 1. Deploy PriceFeedConsumer ────────────────────────────────────
        PriceFeedConsumer consumer = new PriceFeedConsumer(ethUsdFeed);
        console2.log("PriceFeedConsumer deployed at:", address(consumer));

        // ── 2. Deploy PriceDependentVault ─────────────────────────────────
        PriceDependentVault vault = new PriceDependentVault(
            ethUsdFeed,
            withdrawalThreshold
        );
        console2.log("PriceDependentVault deployed at:", address(vault));

        // ── 3. Read current price (verifies feed connectivity) ────────────
        try consumer.getLatestPrice() returns (int256 price) {
            console2.log("Current ETH/USD price (8 dec):", uint256(price));
        } catch {
            console2.log("Warning: price feed not reachable in simulation mode");
        }

        // ── 4. Make a test deposit (0.01 ETH) ────────────────────────────
        vault.deposit{value: 0.01 ether}();
        console2.log("Deposited 0.01 ETH into PriceDependentVault");

        vm.stopBroadcast();

        console2.log("=== Oracle Deployment Summary ===");
        console2.log("Deployer:              ", deployer);
        console2.log("ETH/USD Feed:          ", ethUsdFeed);
        console2.log("PriceFeedConsumer:     ", address(consumer));
        console2.log("PriceDependentVault:   ", address(vault));
        console2.log("Withdrawal Threshold:  $", uint256(withdrawalThreshold) / 1e8);
    }
}
