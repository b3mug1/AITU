// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/extensions/ERC4626.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";

/// @title Vault – ERC-4626 Tokenized Vault with simulated yield
/// @notice Accepts an ERC-20 underlying asset; share price increases when the
///         owner calls harvest() to inject yield into the vault.
contract Vault is ERC4626, ERC20, Ownable {
    using Math for uint256;

    // Events
    event Harvested(address indexed harvester, uint256 yieldAmount);

    /// @param asset_  The underlying ERC-20 token the vault accepts.
    /// @param name_   ERC-20 name for vault shares.
    /// @param symbol_ ERC-20 symbol for vault shares.
    constructor(
        IERC20 asset_,
        string memory name_,
        string memory symbol_
    )
        ERC4626(asset_)
        ERC20(name_, symbol_)
        Ownable(msg.sender)
    {}

    // ===== ERC-4626 core =====

    function deposit(uint256 assets, address receiver)
        public
        override
        returns (uint256 shares)
    {
        return super.deposit(assets, receiver);
    }

    function mint(uint256 shares, address receiver)
        public
        override
        returns (uint256 assets)
    {
        return super.mint(shares, receiver);
    }

    function withdraw(
        uint256 assets,
        address receiver,
        address owner_
    ) public override returns (uint256 shares) {
        return super.withdraw(assets, receiver, owner_);
    }

    function redeem(
        uint256 shares,
        address receiver,
        address owner_
    ) public override returns (uint256 assets) {
        return super.redeem(shares, receiver, owner_);
    }

    // ===== Yield simulation =====

    function harvest(uint256 yieldAmount) external onlyOwner {
        require(yieldAmount > 0, "Vault: zero yield");

        IERC20(asset()).transferFrom(
            msg.sender,
            address(this),
            yieldAmount
        );

        emit Harvested(msg.sender, yieldAmount);
    }

    // ===== Accounting =====

    function totalAssets() public view override returns (uint256) {
        return IERC20(asset()).balanceOf(address(this));
    }

    function convertToShares(uint256 assets)
        public
        view
        override
        returns (uint256)
    {
        uint256 supply = totalSupply();

        return supply == 0
            ? assets
            : assets.mulDiv(
                supply,
                totalAssets(),
                Math.Rounding.Floor
            );
    }

    function convertToAssets(uint256 shares)
        public
        view
        override
        returns (uint256)
    {
        uint256 supply = totalSupply();

        return supply == 0
            ? shares
            : shares.mulDiv(
                totalAssets(),
                supply,
                Math.Rounding.Floor
            );
    }
}