// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

// Version 2: Gas-Optimized Store
contract OptimizedStore {
    struct Item {
        uint128 price;
        uint128 quantity;
        bool available;
    }

    struct PackedData {
        uint128 totalRevenue;
        uint128 nextItemId;
    }

    mapping(uint256 => Item) public items;
    mapping(bytes32 => string) private itemNames;
    mapping(address => uint256[]) public userPurchases;

    PackedData public packedData;
    address public immutable owner;

    event ItemAdded(uint256 indexed itemId, uint256 price);
    event ItemPurchased(uint256 indexed itemId, address indexed buyer, uint256 quantity);

    error NotOwner();
    error ItemNotAvailable();
    error InsufficientQuantity();
    error InsufficientPayment();

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    function addItem(string calldata name, uint128 price, uint128 quantity) external onlyOwner {
        uint256 itemId = packedData.nextItemId;
        items[itemId] = Item({ price: price, quantity: quantity, available: true });
        itemNames[keccak256(abi.encodePacked(itemId))] = name;

        emit ItemAdded(itemId, price);
        unchecked { packedData.nextItemId = uint128(itemId + 1); }
    }

    function purchaseItem(uint256 itemId, uint128 quantity) external payable {
        Item storage item = items[itemId];
        if (!item.available) revert ItemNotAvailable();
        if (item.quantity < quantity) revert InsufficientQuantity();

        uint256 totalCost = uint256(item.price) * quantity;
        if (msg.value < totalCost) revert InsufficientPayment();

        unchecked { item.quantity -= quantity; }
        if (item.quantity == 0) item.available = false;

        userPurchases[msg.sender].push(itemId);
        unchecked { packedData.totalRevenue += uint128(msg.value); }

        emit ItemPurchased(itemId, msg.sender, quantity);

        unchecked {
            if (msg.value > totalCost) {
                payable(msg.sender).transfer(msg.value - totalCost);
            }
        }
    }

    function getItemName(uint256 itemId) external view returns (string memory) {
        return itemNames[keccak256(abi.encodePacked(itemId))];
    }

    function getItemDetails(uint256 itemId) external view returns (uint128 price, uint128 quantity, bool available) {
        Item memory item = items[itemId];
        return (item.price, item.quantity, item.available);
    }

    function getTotalRevenue() external view returns (uint256) { return packedData.totalRevenue; }
    function getNextItemId() external view returns (uint256) { return packedData.nextItemId; }
}
