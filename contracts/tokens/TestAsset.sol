// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { SimpleERC20 } from "./SimpleERC20.sol";

contract TestAsset is SimpleERC20 {
    constructor(string memory n, string memory s, uint8 d, uint256 initial) SimpleERC20(n,s,d,initial) {}
}


