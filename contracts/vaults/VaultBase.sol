// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { IERC20 } from "../interfaces/IERC20.sol";
import { IFundraisingManager, Campaign } from "../interfaces/IFundraisingManager.sol";

abstract contract VaultBase {
    address public admin;
    address public router;
    IERC20 public asset;
    IERC20 public rewardToken;
    uint256 public totalShares;
    mapping(address => uint256) public sharesOf;

    uint256 public rewardPool;
    mapping(address => uint256) public lastClaimTs;
    mapping(address => uint256) public claimed;

    address public manager;
    bool public initialized;

    event Deposited(address indexed who, uint256 amount, uint256 shares);
    event Withdrawn(address indexed who, uint256 shares, uint256 amount);
    event RewardFunded(uint256 amount);
    event RewardClaimed(address indexed who, uint256 amount);
    event EmergencyWithdrawn(address indexed to);

    modifier onlyAdmin() {
        require(msg.sender == admin || msg.sender == router, "NOT_ADMIN");
        _;
    }

    constructor(address _asset, address _reward, address _router) {
        admin = msg.sender;
        asset = IERC20(_asset);
        rewardToken = IERC20(_reward);
        manager = address(0);
        router = _router;
        initialized = true;
    }

    function setManager(address m) external onlyAdmin {
        manager = m;
    }

    function setRouter(address r) external onlyAdmin {
        router = r;
    }

    function assetToken() external view returns (address) { return address(asset); }
    function rewardTokenAddr() external view returns (address) { return address(rewardToken); }

    function deposit(uint256 amount) public virtual {
        require(amount > 0, "ZERO");
        if (manager != address(0)) {
            IFundraisingManager(manager).preDepositCheck(address(this), msg.sender, amount);
        }
        asset.transferFrom(msg.sender, address(this), amount);
        uint256 shares = (totalShares == 0) ? amount : (amount * totalShares) / totalAssets();
        totalShares += shares;
        sharesOf[msg.sender] += shares;
        emit Deposited(msg.sender, amount, shares);
    }

    function withdraw(uint256 shares) public virtual {
        require(sharesOf[msg.sender] >= shares, "NO_SHARES");
        uint256 amount = (shares * totalAssets()) / totalShares;
        asset.transfer(msg.sender, amount);
        sharesOf[msg.sender] -= shares;
        totalShares -= shares;
        emit Withdrawn(msg.sender, shares, amount);
    }

    function totalAssets() public view virtual returns (uint256) {
        return asset.balanceOf(address(this));
    }

    function fundRewards(uint256 amt) external {
        rewardToken.transferFrom(msg.sender, address(this), amt);
        rewardPool += amt;
        emit RewardFunded(amt);
    }

    function claimReward() external virtual {
        uint256 s = sharesOf[msg.sender];
        require(s > 0, "NO_SHARE");
        // do not give reward when softcap is not reached
        if (manager != address(0)) {
            Campaign memory c = IFundraisingManager(manager).getCampaignByVault(address(this));
            uint256 usdValue = IFundraisingManager(manager).consultValue(c.asset, totalAssets());
            require(usdValue <= c.softCapUsd, "SOFT_CAP_NOT_REACHED");
        }
        
        uint256 amount = (rewardPool * s) / (totalShares == 0 ? 1 : totalShares);
        require(rewardPool >= amount, "INSUFF_POOL");
        require(claimed[msg.sender] < amount, "ALREADY_CLAIMED");
        rewardToken.transfer(msg.sender, amount);
        lastClaimTs[msg.sender] = block.timestamp;
        claimed[msg.sender] += amount;
        rewardPool -= amount;
        emit RewardClaimed(msg.sender, amount);
    }

    function emergencyWithdraw(address to) external virtual onlyAdmin {
        require(to != address(0), "INVALID_TO");
        asset.transfer(to, asset.balanceOf(address(this)));
        rewardToken.transfer(to, rewardToken.balanceOf(address(this)));
        emit EmergencyWithdrawn(to);
    }
}


