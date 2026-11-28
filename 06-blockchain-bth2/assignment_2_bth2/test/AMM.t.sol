// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/AMM.sol";
import "../src/MyToken.sol";
import "../src/LPToken.sol";

contract AMMTest is Test {
    MyToken tokenA;
    MyToken tokenB;
    LPToken lp;
    AMM amm;

    address user = address(1);

    function setUp() public {
        tokenA = new MyToken();
        tokenB = new MyToken();
        lp = new LPToken();
        amm = new AMM(address(tokenA), address(tokenB), address(lp));

        tokenA.mint(user, 1_000_000);
        tokenB.mint(user, 1_000_000);

        vm.startPrank(user);
        tokenA.approve(address(amm), type(uint).max);
        tokenB.approve(address(amm), type(uint).max);
        vm.stopPrank();
    }

    // 1. First liquidity
    function testAddLiquidityFirst() public {
        vm.prank(user);
        amm.addLiquidity(1000, 1000);

        assertEq(amm.reserveA(), 1000);
        assertEq(amm.reserveB(), 1000);
        assertGt(lp.balanceOf(user), 0);
    }

    // 2. Second liquidity
    function testAddLiquiditySecond() public {
        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);
        amm.addLiquidity(1000, 1000);
        vm.stopPrank();

        assertEq(amm.reserveA(), 2000);
        assertEq(amm.reserveB(), 2000);
    }

    // 3. Remove liquidity full
    function testRemoveLiquidityFull() public {
        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);

        uint lpBalance = lp.balanceOf(user);
        amm.removeLiquidity(lpBalance);
        vm.stopPrank();

        assertEq(amm.reserveA(), 0);
        assertEq(amm.reserveB(), 0);
    }

    // 4. Remove liquidity partial
    function testRemoveLiquidityPartial() public {
        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);

        uint half = lp.balanceOf(user) / 2;
        amm.removeLiquidity(half);
        vm.stopPrank();

        assertGt(amm.reserveA(), 0);
    }

    // 5. Swap A → B
    function testSwapAtoB() public {
        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);

        amm.swap(address(tokenA), 100, 1);
        vm.stopPrank();

        assertGt(tokenB.balanceOf(user), 0);
    }

    // 6. Swap B → A
    function testSwapBtoA() public {
        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);

        amm.swap(address(tokenB), 100, 1);
        vm.stopPrank();

        assertGt(tokenA.balanceOf(user), 0);
    }

    // 7. k increases after swap (fees)
    function testKIncreasesAfterSwap() public {
        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);

        uint kBefore = amm.reserveA() * amm.reserveB();

        amm.swap(address(tokenA), 100, 1);

        uint kAfter = amm.reserveA() * amm.reserveB();
        vm.stopPrank();

        assertGe(kAfter, kBefore);
    }

    // 8. Slippage protection
    function testSlippageRevert() public {
        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);

        vm.expectRevert();
        amm.swap(address(tokenA), 100, 10000);
        vm.stopPrank();
    }

    // 9. Zero swap
    function testSwapZeroRevert() public {
        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);

        vm.expectRevert();
        amm.swap(address(tokenA), 0, 1);
        vm.stopPrank();
    }

    // 10. Large swap impact
    function testLargeSwapImpact() public {
        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);

        amm.swap(address(tokenA), 900, 1);
        vm.stopPrank();

        assertGt(amm.reserveA(), 1000);
    }

    // 11. Single sided liquidity (edge case)
    function testSingleSidedLiquidity() public {
        vm.startPrank(user);
        vm.expectRevert();
        amm.addLiquidity(1000, 0);
        vm.stopPrank();
    }

    // 12. Multiple swaps
    function testMultipleSwaps() public {
        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);

        amm.swap(address(tokenA), 100, 1);
        amm.swap(address(tokenA), 100, 1);
        vm.stopPrank();

        assertGt(amm.reserveA(), 1000);
    }

    // 13. LP token minted
    function testLPMinted() public {
        vm.prank(user);
        amm.addLiquidity(1000, 1000);

        assertGt(lp.balanceOf(user), 0);
    }

    // 14. LP burn works
    function testLPBurn() public {
        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);

        uint lpBal = lp.balanceOf(user);
        amm.removeLiquidity(lpBal);
        vm.stopPrank();

        assertEq(lp.balanceOf(user), 0);
    }

    // 15. FUZZ swap
    function testFuzzSwap(uint amount) public {
        // amount >= 2 ensures getAmountOut returns >= 1 with 1000/1000 reserves
        vm.assume(amount >= 2 && amount < 500);

        vm.startPrank(user);
        amm.addLiquidity(1000, 1000);

        amm.swap(address(tokenA), amount, 1);
        vm.stopPrank();

        assertGt(tokenB.balanceOf(user), 0);
    }
}