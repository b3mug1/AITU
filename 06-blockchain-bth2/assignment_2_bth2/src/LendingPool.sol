// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function transferFrom(address, address, uint) external returns (bool);
    function transfer(address, uint) external returns (bool);
    function balanceOf(address) external view returns (uint);
}

contract LendingPool {
    IERC20 public immutable token;

    uint public constant LTV = 75; // 75%
    uint public constant LIQ_THRESHOLD = 80;

    struct Position {
        uint collateral;
        uint debt;
        uint lastUpdate;
    }

    mapping(address => Position) public positions;

    uint public constant interestRate = 5; // 5% yearly (simplified)

    constructor(address _token) {
        token = IERC20(_token);
    }

    // Deposit collateral
    function deposit(uint amount) external {
        require(amount > 0, "amount=0");

        token.transferFrom(msg.sender, address(this), amount);

        positions[msg.sender].collateral += amount;
        positions[msg.sender].lastUpdate = block.timestamp;
    }

    // Borrow
    function borrow(uint amount) external {
        Position storage p = positions[msg.sender];

        require(p.collateral > 0, "no collateral");

        uint maxBorrow = (p.collateral * LTV) / 100;
        require(p.debt + amount <= maxBorrow, "exceeds LTV");

        p.debt += amount;
        p.lastUpdate = block.timestamp;

        token.transfer(msg.sender, amount);
    }

    // Repay
    function repay(uint amount) external {
        Position storage p = positions[msg.sender];

        require(p.debt > 0, "no debt");

        token.transferFrom(msg.sender, address(this), amount);

        if (amount >= p.debt) {
            p.debt = 0;
        } else {
            p.debt -= amount;
        }
    }

    // Withdraw
    function withdraw(uint amount) external {
        Position storage p = positions[msg.sender];

        require(p.collateral >= amount, "not enough");

        uint newCollateral = p.collateral - amount;
        uint maxBorrow = (newCollateral * LTV) / 100;

        require(p.debt <= maxBorrow, "would break health");

        p.collateral = newCollateral;

        token.transfer(msg.sender, amount);
    }

    // Liquidation
    function liquidate(address borrower) external {
        Position storage p = positions[borrower];

        require(getHealthFactor(borrower) < 1e18, "healthy");

        uint debt = p.debt;
        uint collateralToSeize = p.collateral;

        p.collateral = 0;
        p.debt = 0;

        // Liquidator repays the borrower's debt, then receives the full collateral
        token.transferFrom(msg.sender, address(this), debt);
        token.transfer(msg.sender, collateralToSeize);
    }

    // Returns the full Position struct (named fields accessible in tests)
    function getPosition(address user) public view returns (Position memory) {
        return positions[user];
    }

    // Health factor
    function getHealthFactor(address user) public view returns (uint) {
        Position memory p = positions[user];

        if (p.debt == 0) return type(uint).max;

        uint maxBorrow = (p.collateral * LIQ_THRESHOLD) / 100;

        return (maxBorrow * 1e18) / p.debt;
    }
}