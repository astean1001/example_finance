// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { VaultBase } from "./VaultBase.sol";
import { IERC20 } from "../interfaces/IERC20.sol";

contract FeeVault is VaultBase {
    uint256 public fee;
    address public feeRecipient;
    uint256 public totalFees;

    event FeeSet(uint256 fee, address feeRecipient);
    event FeesClaimed(address indexed who, uint256 amount);

    constructor(address a, address r, uint256 _fee, address _feeRecipient, address _router) VaultBase(a, r, _router) {
        fee = _fee;
        feeRecipient = _feeRecipient;
    }

    function setFee(uint256 _fee, address _feeRecipient) external onlyAdmin {
        fee = _fee;
        feeRecipient = _feeRecipient;
        emit FeeSet(fee, feeRecipient);
    }

    function claimFees() external onlyAdmin {
        asset.transfer(feeRecipient, totalFees);
        totalFees = 0;
        emit FeesClaimed(feeRecipient, totalFees);
    }

    function deposit(uint256 amount) public override {
        require(amount > 0, "ZERO");
        uint256 feeAmount = amount * (fee / 10000);
        uint256 depositAmount = amount * ((10000 - fee) / 10000);
        totalFees += feeAmount;

        asset.transferFrom(msg.sender, address(this), amount);

        uint256 shares = (totalShares == 0) ? depositAmount : (depositAmount * totalShares) / totalAssets();
        totalShares += shares;
        sharesOf[msg.sender] += shares;
        emit Deposited(msg.sender, amount, shares);
    }
}


