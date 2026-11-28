// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MyToken.sol";

contract MyTokenInvariant is Test {
    MyToken token;

    address user1 = address(1);
    address user2 = address(2);

    function setUp() public {
        token = new MyToken();
        token.mint(user1, 1000);
        token.mint(user2, 1000);

        targetContract(address(token));
    }

    function invariant_NoBalanceExceedsSupply() public view {
        assertLe(token.balanceOf(user1), token.totalSupply());
        assertLe(token.balanceOf(user2), token.totalSupply());
    }
}