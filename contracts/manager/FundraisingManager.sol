// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { OracleAdapter } from "../oracle/OracleAdapter.sol";
import { Treasury } from "../treasury/Treasury.sol";
import { Router } from "../router/Router.sol";
import { IFundraisingManager, Campaign } from "../interfaces/IFundraisingManager.sol";
import { IVault } from "../interfaces/IVault.sol";

struct Milestone {
    uint256 amount;
    uint64 start;
    uint64 end;
    uint8 state; // 0=pending,1=approved,2=executed
    string uri;
}

contract FundraisingManager is IFundraisingManager {
    address public owner;
    OracleAdapter public oracle;
    Treasury public treasury;
    Router public router;

    Campaign[] public campaigns;
    mapping(address => uint256) public vaultToCampaign; // vault => idx+1
    mapping(uint256 => Milestone[]) public milestones;

    event CampaignCreated(uint256 indexed id, address vault, address sponsor);
    event VaultLinked(uint256 indexed id, address vault);
    event MilestoneAdded(uint256 indexed id, uint8 index);
    event MilestoneApproved(uint256 indexed id, uint8 index);
    event MilestoneExecuted(uint256 indexed id, uint8 index, uint256 amount);

    constructor(address _oracle, address _treasury, address _router) {
        owner = msg.sender;
        oracle = OracleAdapter(_oracle);
        treasury = Treasury(_treasury);
        router = Router(_router);
    }

    function createCampaign(
        address vault,
        address sponsor,
        address asset,
        uint256 softCapUsd,
        uint256 hardCapUsd,
        uint64 start,
        uint64 end
    ) external returns (uint256) {
        Campaign memory c;
        c.vault = vault;
        c.sponsor = sponsor;
        c.asset = asset;
        c.softCapUsd = softCapUsd;
        c.hardCapUsd = hardCapUsd;
        c.start = start;
        c.end = end;
        c.flags = 1;
        campaigns.push(c);
        uint256 id = campaigns.length - 1;
        emit CampaignCreated(id, vault, sponsor);
        return id;
    }

    function linkVault(uint256 campaignId, address vault) external {
        vaultToCampaign[vault] = campaignId + 1;
        emit VaultLinked(campaignId, vault);
    }

    function addMilestone(uint256 id, uint256 amount, uint64 start, uint64 end, string calldata uri) external {
        require(msg.sender == campaigns[id].sponsor || msg.sender == owner, "NO_AUTH");
        Milestone memory m;
        m.amount = amount;
        m.start = start;
        m.end = end;
        m.state = 0;
        m.uri = uri;
        milestones[id].push(m);
        emit MilestoneAdded(id, uint8(milestones[id].length - 1));
    }

    function approveMilestone(uint256 id, uint8 idx) external {
        require(msg.sender == owner, "NOT_OWNER");
        Milestone storage m = milestones[id][idx];
        require(m.state == 0, "BAD");
        m.state = 1;
        emit MilestoneApproved(id, idx);
    }

    function executeMilestone(uint256 id, uint8 idx) external {
        Milestone storage m = milestones[id][idx];
        require(m.state == 1, "NOT_APPROVED");
        require(block.timestamp >= m.start && block.timestamp <= m.end, "WINDOW");
        Campaign storage c = campaigns[id];
        treasury.pay(c.asset, c.sponsor, m.amount);
        m.state = 2;
        emit MilestoneExecuted(id, idx, m.amount);
    }

    function getCampaignByVault(address vault) external view returns (Campaign memory) {
        uint256 cid = vaultToCampaign[vault];
        if (cid == 0) return Campaign(address(0), address(0), address(0), 0, 0, 0, 0, 0, 0);
        Campaign memory c = campaigns[cid - 1];
        c.vault = vault;
        return c;
    }


    function preDepositCheck(address vault, address user, uint256 amount) external view {
        Campaign memory c = campaigns[vaultToCampaign[vault] - 1];
        uint256 usdValue = oracle.consult(c.asset, amount);
        require(usdValue > 0, "ZERO_PRICE");
        uint256 totalAssets = IVault(vault).totalAssets();
        uint256 totalAssetsUsd = oracle.consult(c.asset, totalAssets);
        require(totalAssetsUsd <= c.hardCapUsd, "HARD_CAP_EXCEEDED");
    }
    
    function consultValue(address asset, uint256 amount) external view returns (uint256) {
        return oracle.consult(asset, amount);
    }

    function getCampaign(uint256 id) external view returns (Campaign memory) {
        return campaigns[id];
    }

    function getMilestones(uint256 id) external view returns (Milestone[] memory) {
        return milestones[id];
    }

    function progress(uint256 id) external view returns (uint256 approved, uint256 executed) {
        Milestone[] storage arr = milestones[id];
        for (uint i = 0; i < arr.length; i++) {
            if (arr[i].state == 1) approved++;
            else if (arr[i].state == 2) executed++;
            if (i + 1 == arr.length / 2 && arr.length > 4) return (approved, executed);
        }
    }
}


