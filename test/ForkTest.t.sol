// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";

interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address) external view returns (uint256);
}

interface IUniswapV2Router {
    function swapExactETHForTokens(
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external payable returns (uint[] memory amounts);
}

contract ForkTest is Test {
    // Ethereum mainnet addresses
    address constant USDC   = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48;
    address constant ROUTER = 0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D; // Uniswap V2 Router
    address constant WETH   = 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2;

    // Setup
    // vm.createSelectFork forks mainnet at the latest block and activates the fork.
    function setUp() public {
        vm.createSelectFork(vm.envString("MAINNET_RPC_URL"));
    }

    // Test 1: Read USDC total supply from the real mainnet contract
    function testReadUSDCSupply() public {
        uint256 supply = IERC20(USDC).totalSupply();
        emit log_named_uint("USDC Total Supply (6-decimal units)", supply);

        // USDC supply should always be a large positive number
        assertGt(supply, 0, "USDC supply must be > 0");
    }

    // Test 2: Simulate a Uniswap V2 swap (ETH → USDC) 
    function testUniswapSwap() public {
        address user = address(this);

        // Give the test contract 10 ETH on the forked chain
        vm.deal(user, 10 ether);

        // Build the swap path: WETH → USDC
        address[] memory path = new address[](2);
        path[0] = WETH;
        path[1] = USDC;

        uint deadline = block.timestamp + 1 hours;

        // Execute the swap through the real Uniswap V2 Router
        IUniswapV2Router(ROUTER).swapExactETHForTokens{value: 1 ether}(
            0,      // amountOutMin = 0 (accept any amount; fine for testing)
            path,
            user,
            deadline
        );

        uint256 balance = IERC20(USDC).balanceOf(user);
        emit log_named_uint("USDC received after swap", balance);

        // After swapping 1 ETH we should receive some USDC
        assertGt(balance, 0, "Should have received USDC from the swap");
    }

    // Test 3: Demonstrate vm.rollFork
    // Rolls the fork to two different historical blocks and verifies that the
    // USDC total supply differs between them (illustrating state changes over time).
    function testRollForkChangeBlock() public {
        // Two historical mainnet blocks roughly 6 months apart
        uint256 olderBlock  = 17_000_000; // ~Apr 2023
        uint256 newerBlock  = 19_000_000; // ~Jan 2024

        // Roll to the older block and capture supply
        vm.rollFork(olderBlock);
        assertEq(block.number, olderBlock, "Fork should be at the older block");
        uint256 supplyAtOlder = IERC20(USDC).totalSupply();
        emit log_named_uint("USDC supply at block 17_000_000", supplyAtOlder);

        // Roll forward to the newer block and capture supply again
        vm.rollFork(newerBlock);
        assertEq(block.number, newerBlock, "Fork should be at the newer block");
        uint256 supplyAtNewer = IERC20(USDC).totalSupply();
        emit log_named_uint("USDC supply at block 19_000_000", supplyAtNewer);

        // The two reads should differ, proving vm.rollFork changed the chain state
        assertTrue(
            supplyAtOlder != supplyAtNewer,
            "Supply should differ between the two blocks"
        );
    }
}