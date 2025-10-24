// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { ProtocolToken } from "../tokens/ProtocolToken.sol";
import { RewardToken } from "../tokens/RewardToken.sol";
import { TestAsset } from "../tokens/TestAsset.sol";
import { OracleAdapter } from "../oracle/OracleAdapter.sol";
import { Treasury } from "../treasury/Treasury.sol";
import { Router } from "../router/Router.sol";
import { FundraisingManager } from "../manager/FundraisingManager.sol";
import { VaultFactory } from "../factory/VaultFactory.sol";

contract SystemDeployer {
    ProtocolToken public pt;
    RewardToken   public rt;
    TestAsset     public tUSDT;
    TestAsset     public tWETH;

    OracleAdapter     public oracle;
    Treasury          public treasury;
    Router            public router;
    FundraisingManager public manager;
    VaultFactory      public factory;

    event Deployed(address pt, address rt, address oracle, address treasury, address router, address manager, address factory);

    constructor() {
        pt = new ProtocolToken();
        rt = new RewardToken();
        tUSDT = new TestAsset("TestUSDT","tUSDT",6,10_000_000e6);
        tWETH = new TestAsset("WrappedETH","WETH",18,10_000e18);

        oracle = new OracleAdapter(address(tUSDT));
        treasury = new Treasury();
        router = new Router();
        manager = new FundraisingManager(address(oracle), address(treasury), address(router));
        factory = new VaultFactory(address(manager));

        treasury.setPayer(address(manager), true);

        emit Deployed(address(pt), address(rt), address(oracle), address(treasury), address(router), address(manager), address(factory));
    }

    function seedOracle(address asset, address pair) external {
        oracle.setPair(asset, pair);
    }
}


