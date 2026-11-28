// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract GameItems is ERC1155, Ownable {
    using Strings for uint256;

    // Token IDs

    /// @notice Fungible resource: Gold
    uint256 public constant GOLD = 0;
    /// @notice Fungible resource: Wood
    uint256 public constant WOOD = 1;
    /// @notice Fungible resource: Iron
    uint256 public constant IRON = 2;

    /// @notice NFT item: Legendary Sword  (EIP-1155 "semi-fungible" used as unique NFT)
    uint256 public constant LEGENDARY_SWORD = 3;
    /// @notice NFT item: Dragon Shield
    uint256 public constant DRAGON_SHIELD = 4;

    // Crafting recipe costs

    uint256 public constant SWORD_GOLD_COST = 10;
    uint256 public constant SWORD_IRON_COST = 5;

    uint256 public constant SHIELD_WOOD_COST = 8;
    uint256 public constant SHIELD_IRON_COST = 3;

    // State

    string private _baseTokenURI;

    // Events

    event ItemCrafted(address indexed crafter, uint256 indexed itemId);

    // Constructor

    /// @param baseTokenURI  Base URI; token metadata lives at  baseTokenURI/{id}.json
    constructor(string memory baseTokenURI)
        ERC1155(baseTokenURI)
        Ownable(msg.sender)
    {
        _baseTokenURI = baseTokenURI;
    }

    // Minting (owner-only)

    /// @notice Mint `amount` of token `id` to `to`.
    function mint(
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) external onlyOwner {
        _mint(to, id, amount, data);
    }

    /// @notice Batch-mint multiple token types in a single call.
    function mintBatch(
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) external onlyOwner {
        _mintBatch(to, ids, amounts, data);
    }

    // ERC-1155 overrides

    /// @notice Returns URI for token metadata with on-chain ID substitution.
    /// @dev    Follows EIP-1155 metadata URI scheme: base/{id}.json
    function uri(uint256 tokenId)
        public
        view
        override
        returns (string memory)
    {
        return
            string(
                abi.encodePacked(_baseTokenURI, tokenId.toString(), ".json")
            );
    }

    // Transfer helpers (explicit wrappers kept for clarity in tests)

    /// @notice Forward to ERC-1155 safeTransferFrom.
    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) public virtual override {
        super.safeTransferFrom(from, to, id, amount, data);
    }

    /// @notice Forward to ERC-1155 safeBatchTransferFrom.
    function safeBatchTransferFrom(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) public virtual override {
        super.safeBatchTransferFrom(from, to, ids, amounts, data);
    }

    // Crafting

    /// @notice Craft a Legendary Sword by burning 10 Gold + 5 Iron.
    ///         The caller receives 1 LEGENDARY_SWORD.
    function craftLegendarySword() external {
        _burn(msg.sender, GOLD, SWORD_GOLD_COST);
        _burn(msg.sender, IRON, SWORD_IRON_COST);
        _mint(msg.sender, LEGENDARY_SWORD, 1, "");
        emit ItemCrafted(msg.sender, LEGENDARY_SWORD);
    }

    /// @notice Craft a Dragon Shield by burning 8 Wood + 3 Iron.
    ///         The caller receives 1 DRAGON_SHIELD.
    function craftDragonShield() external {
        _burn(msg.sender, WOOD, SHIELD_WOOD_COST);
        _burn(msg.sender, IRON, SHIELD_IRON_COST);
        _mint(msg.sender, DRAGON_SHIELD, 1, "");
        emit ItemCrafted(msg.sender, DRAGON_SHIELD);
    }

    // Admin helpers
    function setBaseURI(string calldata newBaseURI) external onlyOwner {
        _baseTokenURI = newBaseURI;
        // Emit the standard ERC-1155 URI event with id=0 as convention
        emit URI(newBaseURI, 0);
    }
}