// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { IERC20 } from "../interfaces/IERC20.sol";

contract Treasury {
    address public owner;
    mapping(address => uint256) public donated;
    mapping(address => bool)    public allowedPayer;

    event Donated(address indexed from, address indexed token, uint256 amount);
    event Paid(address indexed token, address indexed to, uint256 amount);
    event PayerSet(address indexed who, bool ok);

    constructor() { owner = msg.sender; }

    function setPayer(address who, bool ok) external {
        require(msg.sender == owner, "NOT_OWNER");
        allowedPayer[who] = ok;
        emit PayerSet(who, ok);
    }

    function donate(address token, uint256 amount) external {
        IERC20(token).transferFrom(msg.sender, address(this), amount);
        donated[token] += amount;
        emit Donated(msg.sender, token, amount);
    }

    function pay(address token, address to, uint256 amount) external {
        require(msg.sender == owner || allowedPayer[msg.sender], "NO_AUTH");
        IERC20(token).transfer(to, amount);
        emit Paid(token, to, amount);
    }
}


