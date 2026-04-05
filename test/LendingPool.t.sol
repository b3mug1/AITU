// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/LendingPool.sol";
import "../src/MyToken.sol";

contract LendingPoolTest is Test {
    LendingPool pool;
    MyToken token;

    address user = address(1);
    address liquidator = address(2);

    function setUp() public {
        token = new MyToken();
        pool = new LendingPool(address(token));

        token.mint(user, 1_000_000);
        token.mint(liquidator, 1_000_000);

        vm.startPrank(user);
        token.approve(address(pool), type(uint).max);
        vm.stopPrank();

        vm.startPrank(liquidator);
        token.approve(address(pool), type(uint).max);
        vm.stopPrank();
    }

    // 1. Deposit
    function testDeposit() public {
        vm.prank(user);
        pool.deposit(1000);

        assertEq(pool.getPosition(user).collateral, 1000);
    }

    // 2. Borrow within LTV
    function testBorrow() public {
        vm.startPrank(user);
        pool.deposit(1000);
        pool.borrow(700);
        vm.stopPrank();

        assertEq(pool.getPosition(user).debt, 700);
    }

    // 3. Borrow exceed LTV
    function testBorrowFail() public {
        vm.startPrank(user);
        pool.deposit(1000);

        vm.expectRevert();
        pool.borrow(800);
        vm.stopPrank();
    }

    // 4. Repay full
    function testRepayFull() public {
        vm.startPrank(user);
        pool.deposit(1000);
        pool.borrow(500);
        pool.repay(500);
        vm.stopPrank();

        assertEq(pool.getPosition(user).debt, 0);
    }

    // 5. Repay partial
    function testRepayPartial() public {
        vm.startPrank(user);
        pool.deposit(1000);
        pool.borrow(500);
        pool.repay(200);
        vm.stopPrank();

        assertEq(pool.getPosition(user).debt, 300);
    }

    // 6. Withdraw
    function testWithdraw() public {
        vm.startPrank(user);
        pool.deposit(1000);
        pool.withdraw(500);
        vm.stopPrank();

        assertEq(pool.getPosition(user).collateral, 500);
    }

    // 7. Withdraw breaking health
    function testWithdrawFail() public {
        vm.startPrank(user);
        pool.deposit(1000);
        pool.borrow(700);

        vm.expectRevert();
        pool.withdraw(500);
        vm.stopPrank();
    }

    // 8. Borrow with no collateral
    function testBorrowNoCollateral() public {
        vm.prank(user);

        vm.expectRevert();
        pool.borrow(100);
    }

    // 9. Liquidation
    function testLiquidation() public {
        vm.startPrank(user);
        pool.deposit(1000);
        pool.borrow(700);
        vm.stopPrank();

        // Artificially inflate debt above liquidation threshold (80% of 1000 = 800).
        // token is immutable and interestRate is constant — neither uses a storage slot.
        // positions mapping is therefore at slot 0.
        // Position.debt is the second field (index 1) inside the struct.
        bytes32 baseSlot = keccak256(abi.encode(user, uint256(0)));
        bytes32 debtSlot  = bytes32(uint256(baseSlot) + 1);
        vm.store(address(pool), debtSlot, bytes32(uint256(850)));

        vm.prank(liquidator);
        pool.liquidate(user);

        assertEq(pool.getPosition(user).debt, 0);
    }

    // 10. Health factor
    function testHealthFactor() public {
        vm.startPrank(user);
        pool.deposit(1000);
        pool.borrow(500);
        vm.stopPrank();

        uint hf = pool.getHealthFactor(user);
        assertGt(hf, 1e18);
    }
}
