// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function transferFrom(address, address, uint) external returns (bool);
    function transfer(address, uint) external returns (bool);
    function balanceOf(address) external view returns (uint);
}

interface ILPToken {
    function mint(address, uint) external;
    function burn(address, uint) external;
    function totalSupply() external view returns (uint);
}

contract AMM {
    address public immutable tokenA;
    address public immutable tokenB;
    ILPToken public immutable lpToken;

    uint public reserveA;
    uint public reserveB;

    event LiquidityAdded(address indexed user, uint amountA, uint amountB);
    event LiquidityRemoved(address indexed user, uint amountA, uint amountB);
    event Swap(address indexed user, address indexed tokenIn, uint amountIn, uint amountOut);

    constructor(address _tokenA, address _tokenB, address _lpToken) {
        tokenA = _tokenA;
        tokenB = _tokenB;
        lpToken = ILPToken(_lpToken);
    }

    function addLiquidity(uint amountA, uint amountB) external {
        require(amountA > 0 && amountB > 0, "zero amount");

        IERC20(tokenA).transferFrom(msg.sender, address(this), amountA);
        IERC20(tokenB).transferFrom(msg.sender, address(this), amountB);

        uint liquidity;
        if (lpToken.totalSupply() == 0) {
            liquidity = sqrt(amountA * amountB);
        } else {
            liquidity = min(
                (amountA * lpToken.totalSupply()) / reserveA,
                (amountB * lpToken.totalSupply()) / reserveB
            );
        }

        lpToken.mint(msg.sender, liquidity);

        reserveA += amountA;
        reserveB += amountB;

        emit LiquidityAdded(msg.sender, amountA, amountB);
    }

    function removeLiquidity(uint liquidity) external {
        uint totalSupply = lpToken.totalSupply();

        uint amountA = (liquidity * reserveA) / totalSupply;
        uint amountB = (liquidity * reserveB) / totalSupply;

        lpToken.burn(msg.sender, liquidity);

        reserveA -= amountA;
        reserveB -= amountB;

        IERC20(tokenA).transfer(msg.sender, amountA);
        IERC20(tokenB).transfer(msg.sender, amountB);

        emit LiquidityRemoved(msg.sender, amountA, amountB);
    }

    function swap(address tokenIn, uint amountIn, uint minOut) external {
        require(amountIn > 0, "amount=0");

        bool isTokenA = tokenIn == tokenA;

        (uint reserveIn, uint reserveOut) = isTokenA
            ? (reserveA, reserveB)
            : (reserveB, reserveA);

        IERC20(tokenIn).transferFrom(msg.sender, address(this), amountIn);

        uint amountOut = getAmountOut(amountIn, reserveIn, reserveOut);
        require(amountOut >= minOut, "slippage");

        address tokenOut = isTokenA ? tokenB : tokenA;

        IERC20(tokenOut).transfer(msg.sender, amountOut);

        if (isTokenA) {
            reserveA += amountIn;
            reserveB -= amountOut;
        } else {
            reserveB += amountIn;
            reserveA -= amountOut;
        }

        emit Swap(msg.sender, tokenIn, amountIn, amountOut);
    }

    function getAmountOut(uint amountIn, uint reserveIn, uint reserveOut)
        public
        pure
        returns (uint)
    {
        uint amountInWithFee = amountIn * 997;
        return (amountInWithFee * reserveOut) / (reserveIn * 1000 + amountInWithFee);
    }

    function sqrt(uint y) internal pure returns (uint z) {
        if (y > 3) {
            z = y;
            uint x = y / 2 + 1;
            while (x < z) {
                z = x;
                x = (y / x + x) / 2;
            }
        } else if (y != 0) {
            z = 1;
        }
    }

    function min(uint x, uint y) internal pure returns (uint) {
        return x < y ? x : y;
    }
}