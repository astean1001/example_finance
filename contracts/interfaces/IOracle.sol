// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

interface IOracle {
    function consult(address asset, uint256 amount) external view returns (uint256);
}