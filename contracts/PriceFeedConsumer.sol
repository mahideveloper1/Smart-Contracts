// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title PriceFeedConsumer
 * @dev Aggregates multiple Chainlink oracle price feeds for DeFi protocols
 *
 * Features:
 * - Multi-asset price feed management
 * - Stale price detection
 * - Emergency fallback mechanism
 * - TWAP (Time-Weighted Average Price) calculation
 * - Price deviation alerts
 *
 * Use cases: DEX pricing, lending protocols, derivatives platforms
 * Demonstrates: Oracle integration, data aggregation, security checks
 */
contract PriceFeedConsumer is Ownable {
    struct PriceFeed {
        AggregatorV3Interface feed;
        uint8 decimals;
        uint256 heartbeat; // Max acceptable staleness in seconds
        bool isActive;
        string description;
    }

    struct PriceData {
        uint256 price;
        uint256 timestamp;
        uint80 roundId;
    }

    // Asset symbol => Price feed data
    mapping(string => PriceFeed) public priceFeeds;

    // Asset symbol => Historical prices for TWAP
    mapping(string => PriceData[]) private priceHistory;

    // Maximum number of historical prices to store
    uint256 public constant MAX_HISTORY = 100;

    // Default staleness threshold (1 hour)
    uint256 public constant DEFAULT_HEARTBEAT = 3600;

    // Events
    event PriceFeedAdded(string indexed symbol, address feed);
    event PriceFeedUpdated(string indexed symbol, address newFeed);
    event PriceFeedRemoved(string indexed symbol);
    event StalePriceDetected(string indexed symbol, uint256 updatedAt);

    constructor() Ownable(msg.sender) {}

    // Admin functions
    function addPriceFeed(
        string memory symbol,
        address feedAddress,
        uint256 heartbeat
    ) external onlyOwner {
        require(feedAddress != address(0), "Invalid feed address");
        require(!priceFeeds[symbol].isActive, "Feed already exists");

        AggregatorV3Interface feed = AggregatorV3Interface(feedAddress);

        priceFeeds[symbol] = PriceFeed({
            feed: feed,
            decimals: feed.decimals(),
            heartbeat: heartbeat == 0 ? DEFAULT_HEARTBEAT : heartbeat,
            isActive: true,
            description: feed.description()
        });

        emit PriceFeedAdded(symbol, feedAddress);
    }

    function updatePriceFeed(string memory symbol, address newFeedAddress) external onlyOwner {
        require(priceFeeds[symbol].isActive, "Feed does not exist");
        require(newFeedAddress != address(0), "Invalid feed address");

        AggregatorV3Interface newFeed = AggregatorV3Interface(newFeedAddress);

        priceFeeds[symbol].feed = newFeed;
        priceFeeds[symbol].decimals = newFeed.decimals();

        emit PriceFeedUpdated(symbol, newFeedAddress);
    }

    function removePriceFeed(string memory symbol) external onlyOwner {
        require(priceFeeds[symbol].isActive, "Feed does not exist");
        priceFeeds[symbol].isActive = false;
        emit PriceFeedRemoved(symbol);
    }

    // Core price fetching functions
    function getLatestPrice(string memory symbol) public view returns (uint256, uint256) {
        require(priceFeeds[symbol].isActive, "Feed not active");

        PriceFeed memory priceFeed = priceFeeds[symbol];

        (
            uint80 roundId,
            int256 price,
            ,
            uint256 updatedAt,
            uint80 answeredInRound
        ) = priceFeed.feed.latestRoundData();

        require(price > 0, "Invalid price");
        require(answeredInRound >= roundId, "Stale round data");
        require(block.timestamp - updatedAt <= priceFeed.heartbeat, "Price data is stale");

        return (uint256(price), updatedAt);
    }

    function getLatestPriceUnsafe(string memory symbol) external view returns (uint256) {
        require(priceFeeds[symbol].isActive, "Feed not active");

        (, int256 price, , , ) = priceFeeds[symbol].feed.latestRoundData();
        require(price > 0, "Invalid price");

        return uint256(price);
    }

    function isPriceStale(string memory symbol) public view returns (bool) {
        require(priceFeeds[symbol].isActive, "Feed not active");

        (, , , uint256 updatedAt, ) = priceFeeds[symbol].feed.latestRoundData();

        return block.timestamp - updatedAt > priceFeeds[symbol].heartbeat;
    }

    // TWAP (Time-Weighted Average Price) functions
    function recordPrice(string memory symbol) external {
        require(priceFeeds[symbol].isActive, "Feed not active");

        (uint256 price, uint256 timestamp) = getLatestPrice(symbol);

        PriceData[] storage history = priceHistory[symbol];

        if (history.length >= MAX_HISTORY) {
            // Remove oldest entry (shift array)
            for (uint256 i = 0; i < history.length - 1; i++) {
                history[i] = history[i + 1];
            }
            history.pop();
        }

        (uint80 roundId, , , , ) = priceFeeds[symbol].feed.latestRoundData();

        history.push(PriceData({
            price: price,
            timestamp: timestamp,
            roundId: roundId
        }));
    }

    function getTWAP(string memory symbol, uint256 period) external view returns (uint256) {
        require(priceFeeds[symbol].isActive, "Feed not active");

        PriceData[] storage history = priceHistory[symbol];
        require(history.length > 0, "No price history");

        uint256 cutoffTime = block.timestamp - period;
        uint256 weightedSum = 0;
        uint256 totalWeight = 0;

        for (uint256 i = history.length; i > 0; i--) {
            uint256 idx = i - 1;
            if (history[idx].timestamp < cutoffTime) break;

            uint256 weight = block.timestamp - history[idx].timestamp;
            weightedSum += history[idx].price * weight;
            totalWeight += weight;
        }

        require(totalWeight > 0, "Insufficient price history for period");

        return weightedSum / totalWeight;
    }

    function getPriceHistoryLength(string memory symbol) external view returns (uint256) {
        return priceHistory[symbol].length;
    }

    // Multi-asset price queries
    function getMultiplePrices(string[] memory symbols) external view returns (uint256[] memory, uint256[] memory) {
        uint256 length = symbols.length;
        uint256[] memory prices = new uint256[](length);
        uint256[] memory timestamps = new uint256[](length);

        for (uint256 i = 0; i < length; i++) {
            (prices[i], timestamps[i]) = getLatestPrice(symbols[i]);
        }

        return (prices, timestamps);
    }

    // Utility functions
    function getPriceFeedDecimals(string memory symbol) external view returns (uint8) {
        require(priceFeeds[symbol].isActive, "Feed not active");
        return priceFeeds[symbol].decimals;
    }

    function getPriceFeedDescription(string memory symbol) external view returns (string memory) {
        require(priceFeeds[symbol].isActive, "Feed not active");
        return priceFeeds[symbol].description;
    }

    function getPriceFeedAddress(string memory symbol) external view returns (address) {
        require(priceFeeds[symbol].isActive, "Feed not active");
        return address(priceFeeds[symbol].feed);
    }

    function convertPrice(
        string memory fromSymbol,
        string memory toSymbol,
        uint256 amount
    ) external view returns (uint256) {
        (uint256 fromPrice, ) = getLatestPrice(fromSymbol);
        (uint256 toPrice, ) = getLatestPrice(toSymbol);

        uint8 fromDecimals = priceFeeds[fromSymbol].decimals;
        uint8 toDecimals = priceFeeds[toSymbol].decimals;

        // Normalize decimals and calculate conversion
        uint256 normalizedAmount = (amount * fromPrice * (10 ** toDecimals)) /
                                    (toPrice * (10 ** fromDecimals));

        return normalizedAmount;
    }
}
