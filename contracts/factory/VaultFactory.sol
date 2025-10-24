// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { BasicVault } from "../vaults/BasicVault.sol";
import { EtherVault } from "../vaults/EtherVault.sol";
import { UpgradableVault } from "../vaults/UpgradableVault.sol";
import { FundraisingManager } from "../manager/FundraisingManager.sol";

contract VaultFactory {
    address public owner;
    FundraisingManager public manager;
    address[] public allVaults;

    event VaultCreated(address indexed vault, string vtype);
    event CampaignCreatedIndexed(uint256 indexed id, address vault);

    constructor(address mgr) {
        owner = msg.sender;
        manager = FundraisingManager(mgr);
    }

    function createBasic(address asset, address reward, address router) external returns (address) {
        BasicVault v = new BasicVault(asset, reward, router);
        allVaults.push(address(v));
        emit VaultCreated(address(v), "Basic");
        emit VaultCreated(address(v), "Basic");
        return address(v);
    }

    function createEtherOnly(address reward, address router) external returns (address) {
        EtherVault v = new EtherVault(reward, router);
        allVaults.push(address(v));
        emit VaultCreated(address(v), "EtherOnly");
        uint256 id = manager.createCampaign(address(v), msg.sender, address(0), 0, 0, uint64(block.timestamp), uint64(block.timestamp + 30 days));
        emit CampaignCreatedIndexed(id, address(v));
        emit VaultCreated(address(v), "EtherOnly");
        manager.linkVault(id + 1, address(v));
        return address(v);
    }

    function createUpgradable(address asset, address reward, address router) external returns (address) {
        UpgradableVault v = new UpgradableVault(asset, reward, router);
        allVaults.push(address(v));
        emit VaultCreated(address(v), "Upgradable");
        return address(v);
    }

    function listVaults() external view returns (address[] memory) {
        return allVaults;
    }
}


