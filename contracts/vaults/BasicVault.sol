// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { VaultBase } from "./VaultBase.sol";

contract BasicVault is VaultBase {
    constructor(address a, address r, address _router) VaultBase(a, r, _router) {}
}


