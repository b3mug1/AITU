// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title AggregatorV3Interface – Minimal Chainlink price-feed interface
interface AggregatorV3Interface {
    function decimals() external view returns (uint8);

    function latestRoundData()
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        );
}

/// @title PriceFeedConsumer – Reads an ETH/USD Chainlink price feed
/// @notice Demonstrates proper stale-price detection and decimal normalisation.
contract PriceFeedConsumer {
    AggregatorV3Interface public immutable priceFeed;

    /// @notice Maximum age of a price before it's considered stale
    uint256 public constant STALENESS_THRESHOLD = 1 hours;

    /// @param feedAddress Address of Chainlink price feed
    constructor(address feedAddress) {
        require(feedAddress != address(0), "PriceFeedConsumer: zero address");
        priceFeed = AggregatorV3Interface(feedAddress);
    }

    /// @notice Returns latest ETH/USD price (обычно с 8 decimals)
    function getLatestPrice() public view returns (int256 price) {
        (
            uint80 roundId,
            int256 answer,
            ,
            uint256 updatedAt,
            uint80 answeredInRound
        ) = priceFeed.latestRoundData();

        // Проверка на "устаревшую" цену
        require(
            block.timestamp <= updatedAt + STALENESS_THRESHOLD,
            "PriceFeedConsumer: stale price"
        );

        // Проверка на корректность раунда
        require(
            answeredInRound >= roundId,
            "PriceFeedConsumer: incomplete round"
        );

        // Цена должна быть положительной
        require(answer > 0, "PriceFeedConsumer: non-positive price");

        return answer;
    }

    /// @notice Возвращает цену в формате 18 decimals (WAD)
    function getLatestPriceWAD() external view returns (uint256) {
        int256 price = getLatestPrice();
        uint8 _feedDecimals = priceFeed.decimals(); // обычно 8

        return uint256(price) * 10 ** (18 - _feedDecimals);
    }

    /// @notice Возвращает количество decimals у фида
    function getFeedDecimals() external view returns (uint8) {
        return priceFeed.decimals();
    }
}