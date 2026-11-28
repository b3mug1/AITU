// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/GameItems.sol";
import "../src/MockERC20.sol";
import "../src/Vault.sol";

/// @notice Deploy GameItems (ERC-1155) and Vault (ERC-4626) to an L2 testnet.
///         Set the following environment variables before running:
///
///         PRIVATE_KEY            – deployer private key (with 0x prefix)
///         BASE_URI               – base metadata URI, e.g. "https://game.example/metadata/"
///
///  Usage (Arbitrum Sepolia):
///    forge script script/DeployL2.s.sol \
///      --rpc-url arbitrum_sepolia \
///      --broadcast \
///      --verify \
///      -vvvv
contract DeployL2 is Script {
    function run() external {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer    = vm.addr(deployerKey);
        string memory baseURI = vm.envOr(
            "BASE_URI",
            string("https://game.example/metadata/")
        );

        vm.startBroadcast(deployerKey);

        // ── 1. Deploy GameItems (ERC-1155) ──────────────────────────────────
        GameItems gameItems = new GameItems(baseURI);
        console2.log("GameItems deployed at:", address(gameItems));

        // ── 2. Deploy underlying ERC-20 asset (mUSDC) ───────────────────────
        MockERC20 usdc = new MockERC20("Mock USDC", "mUSDC", 18);
        console2.log("MockERC20 (mUSDC) deployed at:", address(usdc));

        // ── 3. Deploy ERC-4626 Vault ─────────────────────────────────────────
        Vault vault = new Vault(
            IERC20(address(usdc)),
            "Yield-mUSDC Vault",
            "yvmUSDC"
        );
        console2.log("Vault deployed at:", address(vault));

        // ── 4. Mint some resources to deployer for demo transactions ─────────
        gameItems.mint(deployer, gameItems.GOLD(), 100, "");
        gameItems.mint(deployer, gameItems.WOOD(), 80,  "");
        gameItems.mint(deployer, gameItems.IRON(), 50,  "");
        console2.log("Minted initial resources to deployer");

        // ── 5. Mint USDC and make a vault deposit ────────────────────────────
        usdc.mint(deployer, 10_000e18);
        usdc.approve(address(vault), 10_000e18);
        vault.deposit(1_000e18, deployer);
        console2.log("Deposited 1000 mUSDC into Vault");

        // ── 6. Craft a Legendary Sword (burns Gold + Iron) ───────────────────
        gameItems.mint(deployer, gameItems.GOLD(), gameItems.SWORD_GOLD_COST(), "");
        gameItems.mint(deployer, gameItems.IRON(), gameItems.SWORD_IRON_COST(), "");
        gameItems.craftLegendarySword();
        console2.log("Crafted 1 Legendary Sword");

        // ── 7. Harvest yield in Vault ────────────────────────────────────────
        usdc.approve(address(vault), 500e18);
        vault.harvest(500e18);
        console2.log("Harvested 500 mUSDC yield into Vault");

        vm.stopBroadcast();

        // ── Summary ──────────────────────────────────────────────────────────
        console2.log("=== Deployment Summary ===");
        console2.log("Network:    L2 Testnet (see --rpc-url flag)");
        console2.log("Deployer:   ", deployer);
        console2.log("GameItems:  ", address(gameItems));
        console2.log("mUSDC:      ", address(usdc));
        console2.log("Vault:      ", address(vault));
    }
}
