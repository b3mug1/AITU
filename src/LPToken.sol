// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract LPToken {
    string public constant name = "LP Token";
    string public constant symbol = "LPT";
    uint8 public constant decimals = 18;

    uint public totalSupply;
    mapping(address => uint) public balanceOf;

    function mint(address to, uint amount) external {
        balanceOf[to] += amount;
        totalSupply += amount;
    }

    function burn(address from, uint amount) external {
        balanceOf[from] -= amount;
        totalSupply -= amount;
    }
}