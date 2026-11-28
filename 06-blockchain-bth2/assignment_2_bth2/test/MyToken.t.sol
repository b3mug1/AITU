// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MyToken.sol";

contract MyTokenTest is Test {
    MyToken token;

    address user1 = address(1);
    address user2 = address(2);

    function setUp() public {
        token = new MyToken();
        token.mint(user1, 1000);
    }

    // 1. Mint test
    function testMint() public {
        token.mint(user2, 500);
        assertEq(token.balanceOf(user2), 500);
        assertEq(token.totalSupply(), 1500);
    }

    // 2. Transfer test
    function testTransfer() public {
        vm.prank(user1);
        token.transfer(user2, 200);

        assertEq(token.balanceOf(user2), 200);
        assertEq(token.balanceOf(user1), 800);
    }

    // 3. Transfer fail (insufficient balance)
    function testTransferFailInsufficientBalance() public {
        vm.prank(user2);
        vm.expectRevert();
        token.transfer(user1, 100);
    }

    // 4. Transfer zero
    function testTransferZero() public {
        vm.prank(user1);
        token.transfer(user2, 0);

        assertEq(token.balanceOf(user2), 0);
    }

    // 5. Approve test
    function testApprove() public {
        vm.prank(user1);
        token.approve(user2, 300);

        assertEq(token.allowance(user1, user2), 300);
    }

    // 6. Approve overwrite
    function testApproveOverwrite() public {
        vm.prank(user1);
        token.approve(user2, 300);

        vm.prank(user1);
        token.approve(user2, 100);

        assertEq(token.allowance(user1, user2), 100);
    }

    // 7. TransferFrom success
    function testTransferFrom() public {
        vm.startPrank(user1);
        token.approve(user2, 300);
        vm.stopPrank();

        vm.prank(user2);
        token.transferFrom(user1, user2, 200);

        assertEq(token.balanceOf(user2), 200);
        assertEq(token.balanceOf(user1), 800);
    }

    // 8. TransferFrom fail (no allowance)
    function testTransferFromFailNoAllowance() public {
        vm.prank(user2);
        vm.expectRevert();
        token.transferFrom(user1, user2, 100);
    }

    // 9. TransferFrom fail (not enough balance)
    function testTransferFromFailBalance() public {
        vm.startPrank(user1);
        token.approve(user2, 2000);
        vm.stopPrank();

        vm.prank(user2);
        vm.expectRevert();
        token.transferFrom(user1, user2, 2000);
    }

    // 10. Multiple mint
    function testMultipleMint() public {
        token.mint(user1, 500);
        assertEq(token.balanceOf(user1), 1500);
    }

    // FUZZ TEST
    function testFuzzTransfer(uint256 amount) public {
        vm.assume(amount <= 1000);

        vm.prank(user1);
        token.transfer(user2, amount);

        assertEq(token.balanceOf(user2), amount);
    }
}