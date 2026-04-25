// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title MockAggregator – Chainlink price feed mock (для тестов)
contract MockAggregator {

    int256 private _answer;
    uint8 private _decimals;
    uint256 private _updatedAt;
    uint80 private _roundId;

    constructor(int256 initialAnswer, uint8 decimals_) {
        _answer = initialAnswer;
        _decimals = decimals_;
        _updatedAt = block.timestamp;
        _roundId = 1;
    }

    // ===== Test helpers =====

    function setAnswer(int256 answer) external {
        _answer = answer;
        _roundId++;
        _updatedAt = block.timestamp;
    }

    /// @notice Позволяет вручную задать время обновления (для теста stale price)
    function setUpdatedAt(uint256 updatedAt) external {
        _updatedAt = updatedAt;
    }

    // ===== Chainlink interface =====

    function decimals() external view returns (uint8) {
        return _decimals;
    }

    function latestRoundData()
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        )
    {
        return (
            _roundId,
            _answer,
            _updatedAt,
            _updatedAt,
            _roundId
        );
    }
}