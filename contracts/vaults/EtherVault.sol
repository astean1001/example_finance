// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { IERC20 } from "../interfaces/IERC20.sol";

contract EtherVault {
    address public admin;
    address public router;
    address public manager;
    uint256 public totalShares;
    mapping(address => uint256) public sharesOf;

    uint256 public rewardPool;
    mapping(address => uint256) public lastClaimTs;
    IERC20 public rewardToken;

    event DepositedETH(address indexed who, uint256 amount, uint256 shares);
    event WithdrawnETH(address indexed who, uint256 shares, uint256 amount);
    event RewardFunded(address indexed who, uint256 amount);
    event RewardClaimed(address indexed who, uint256 amount);
    event EmergencyWithdrawn(address indexed to);

    constructor(address _rewardToken, address _router) {
        admin = msg.sender;
        rewardToken = IERC20(_rewardToken);
        router = _router;
    }

    receive() external payable {
        uint256 shares = (totalShares == 0) ? msg.value : (msg.value * totalShares) / address(this).balance;
        totalShares += shares;
        sharesOf[msg.sender] += shares;
        emit DepositedETH(msg.sender, msg.value, shares);
    }

    function withdraw(uint256 shares) external {
        require(sharesOf[msg.sender] >= shares, "NO_SHARES");
        uint256 amount = (shares * address(this).balance) / totalShares;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "ETH_SEND_FAIL");
        sharesOf[msg.sender] -= shares;
        totalShares -= shares;
        emit WithdrawnETH(msg.sender, shares, amount);
    }

    function fundRewards(uint256 amt) external {
        rewardToken.transferFrom(msg.sender, address(this), amt);
        rewardPool += amt;
        emit RewardFunded(msg.sender, amt);
    }

    function claimReward() external {
        uint256 s = sharesOf[msg.sender];
        require(s > 0, "NO_SHARE");
        uint256 amount = (rewardPool * s) / (totalShares == 0 ? 1 : totalShares);
        rewardToken.transfer(msg.sender, amount);
        lastClaimTs[msg.sender] = block.timestamp;
        emit RewardClaimed(msg.sender, amount);
    }

    function emergencyWithdraw(address to) external {
        require(msg.sender == admin || msg.sender == router, "NOT_ADMIN");
        require(to != address(0), "INVALID_TO");
        (bool ok, ) = to.call{value: address(this).balance}("");
        require(ok, "ETH_SEND_FAIL");
        rewardToken.transfer(to, rewardToken.balanceOf(address(this)));
        emit EmergencyWithdrawn(to);
    }
}


