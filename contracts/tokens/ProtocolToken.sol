// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { SimpleERC20 } from "./SimpleERC20.sol";

contract ProtocolToken is SimpleERC20 {
    constructor() SimpleERC20("ProtocolToken","PT",18,1_000_000e18) {}
}


