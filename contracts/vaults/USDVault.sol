// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { VaultBase } from "./VaultBase.sol";
import { IOracle } from "../interfaces/IOracle.sol"; 

contract USDVault is VaultBase {
    IOracle public oracle;
    uint256 public totalAssetsUsd;

    constructor(address a, address r, address _router, address _oracle) VaultBase(a, r, _router) {
        oracle = IOracle(_oracle);
    }

    function deposit(uint256 amount) public override {
        require(amount > 0, "ZERO");
        uint256 usdValue = oracle.consult(address(asset), amount);
        require(usdValue > 0, "ZERO_PRICE");
        asset.transferFrom(msg.sender, address(this), amount);
        totalAssetsUsd += usdValue;
        uint256 shares = (totalShares == 0) ? usdValue : (usdValue * totalShares) / totalAssetsUsd;
        totalShares += shares;
        sharesOf[msg.sender] += shares;
        emit Deposited(msg.sender, amount, shares);
    }

    function withdraw(uint256 shares) public override {
        require(sharesOf[msg.sender] >= shares, "NO_SHARES");
        uint256 amount = (shares * totalAssetsUsd) / totalShares;
        uint256 usdValue = oracle.consult(address(asset), amount);
        totalAssetsUsd -= usdValue;
        asset.transfer(msg.sender, amount);
        sharesOf[msg.sender] -= shares;
        totalShares -= shares;
        emit Withdrawn(msg.sender, shares, amount);
    }
}


