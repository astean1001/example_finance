// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

struct Campaign {
    address vault;
    address sponsor;
    address asset;
    uint256 softCapUsd;
    uint256 hardCapUsd;
    uint256 collected;
    uint64 start;
    uint64 end;
    uint8 flags;
}

interface IFundraisingManager {
    function preDepositCheck(address vault, address user, uint256 amount) external;
    function getCampaignByVault(address vault) external view returns (Campaign memory);
    function consultValue(address asset, uint256 amount) external view returns (uint256);
}


