// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { IUniswapV2Pair } from "../interfaces/IUniswapV2Pair.sol";
import { IVault } from "../interfaces/IVault.sol";

contract OracleAdapter {
    address public owner;
    address public usdt;
    mapping(address => address) public assetPair; // asset => pair (USDT-asset)

    event PairSet(address indexed asset, address indexed pair);

    constructor(address _usdt) {
        owner = msg.sender;
        usdt = _usdt;
    }

    function setPair(address asset, address pair) external {
        require(msg.sender == owner, "NOT_OWNER");
        assetPair[asset] = pair;
        emit PairSet(asset, pair);
    }

    function _getPriceUSDT(address asset) internal view returns (uint256 price1e6) {
        address pair = assetPair[asset];
        if (pair == address(0)) return 0;
        (uint112 r0, uint112 r1, ) = IUniswapV2Pair(pair).getReserves();
        address t0 = IUniswapV2Pair(pair).token0();
        if (t0 == usdt) {
            if (r1 == 0) return 0;
            return (uint256(r0) * 1e6) / uint256(r1);
        } else {
            if (r0 == 0) return 0;
            return (uint256(r1) * 1e6) / uint256(r0);
        }
    }

    function consult(address asset, uint256 amount) external view returns (uint256) {
        uint256 p = _getPriceUSDT(asset); // 1 asset -> USDT(1e6)
        return (amount * p) / 1e6;
    }
}


