// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

interface IVault {
    function donate() external;
    function assetToken() external view returns (address);
    function rewardTokenAddr() external view returns (address);
    function totalAssets() external view returns (uint256);
    function totalShares() external view returns (uint256);
    function sharesOf(address user) external view returns (uint256);
    function deposit(uint256 amount) external;
    function withdraw(uint256 shares) external;
    function claimReward() external;
    function emergencyWithdraw(address to) external;
    function fundRewards(uint256 amt) external;
}