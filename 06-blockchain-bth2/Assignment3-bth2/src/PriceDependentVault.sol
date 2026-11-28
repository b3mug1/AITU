// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./PriceFeedConsumer.sol";

/// @title PriceDependentVault – ETH vault with price-gated withdrawals
contract PriceDependentVault is PriceFeedConsumer {

    // ===== State =====

    /// @notice Minimum ETH/USD price (8 decimals) required to withdraw
    int256 public withdrawalPriceThreshold;

    /// @notice User balances (in wei)
    mapping(address => uint256) public deposits;

    uint256 public totalDeposits;

    // ===== Events =====

    event Deposited(address indexed depositor, uint256 amount);
    event Withdrawn(address indexed depositor, uint256 amount, int256 ethPrice);
    event ThresholdUpdated(int256 oldThreshold, int256 newThreshold);

    // ===== Constructor =====

    constructor(address feedAddress, int256 _withdrawalThreshold)
        PriceFeedConsumer(feedAddress)
    {
        require(_withdrawalThreshold > 0, "PriceDependentVault: invalid threshold");
        withdrawalPriceThreshold = _withdrawalThreshold;
    }

    // ===== Deposit =====

    receive() external payable {
        _deposit(msg.sender);
    }

    function deposit() external payable {
        _deposit(msg.sender);
    }

    function _deposit(address depositor) internal {
        require(msg.value > 0, "PriceDependentVault: zero deposit");

        deposits[depositor] += msg.value;
        totalDeposits += msg.value;

        emit Deposited(depositor, msg.value);
    }

    // ===== Withdraw =====

    function withdraw(uint256 amount) external {
        require(amount > 0, "PriceDependentVault: zero amount");
        require(deposits[msg.sender] >= amount, "PriceDependentVault: insufficient balance");

        int256 currentPrice = getLatestPrice();

        require(
            currentPrice >= withdrawalPriceThreshold,
            "PriceDependentVault: ETH price below threshold"
        );

        // CEI pattern
        deposits[msg.sender] -= amount;
        totalDeposits -= amount;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "PriceDependentVault: ETH transfer failed");

        emit Withdrawn(msg.sender, amount, currentPrice);
    }

    // ===== Views =====

    function getUSDValue(uint256 ethAmount)
        external
        view
        returns (uint256 usdValue)
    {
        int256 price = getLatestPrice(); // 8 decimals

        // usdValue (8 decimals) = ethAmount * price / 1e18
        usdValue = (ethAmount * uint256(price)) / 1e18;
    }

    function balanceOf(address depositor)
        external
        view
        returns (uint256)
    {
        return deposits[depositor];
    }
}