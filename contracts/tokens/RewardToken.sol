// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { IERC777Recipient } from "../vendor/ERC777/IERC777Recipient.sol";
import { IERC777 } from "../vendor/ERC777/IERC777.sol";

contract RewardToken is IERC777 {
    string private _name = "RewardToken";
    string private _symbol = "RT";
    uint8  private _decimals = 18;
    address public manager;

    mapping(address => uint256) private _balanceOf;
    uint256 private _totalSupply;

    mapping(address => mapping(address => bool)) private _operator;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event AuthorizedOperator(address indexed operator, address indexed tokenHolder);
    event RevokedOperator(address indexed operator, address indexed tokenHolder);

    constructor() {
        _mint(msg.sender, 1_000_000e18, "", "");
        manager = msg.sender;
    }

    modifier onlyManager() {
        require(msg.sender == manager, "NOT_MANAGER");
        _;
    }

    function setManager(address _manager) external onlyManager {
        manager = _manager;
    }

    function name() external view returns (string memory) { return _name; }
    function symbol() external view returns (string memory) { return _symbol; }
    function granularity() external pure returns (uint256) { return 1; }
    function totalSupply() external view returns (uint256) { return _totalSupply; }
    function balanceOf(address tokenHolder) external view returns (uint256) { return _balanceOf[tokenHolder]; }

    function send(address recipient, uint256 amount, bytes calldata data) external {
        _send(msg.sender, msg.sender, recipient, amount, data, "", true);
    }

    function authorizeOperator(address operator) external {

        _operator[msg.sender][operator] = true;
        emit AuthorizedOperator(operator, msg.sender);
    }

    function revokeOperator(address operator) external {
        _operator[msg.sender][operator] = false;
        emit RevokedOperator(operator, msg.sender);
    }

    function isOperatorFor(address operator, address tokenHolder) public view returns (bool) {
        return operator == tokenHolder || _operator[tokenHolder][operator] || msg.sender == manager;
    }

    function operatorSend(address sender, address recipient, uint256 amount, bytes calldata data, bytes calldata operatorData) external {
        require(isOperatorFor(msg.sender, sender), "NOT_OPERATOR");
        _send(msg.sender, sender, recipient, amount, data, operatorData, true);
    }

    function burn(uint256 amount, bytes calldata data) external {
        _burn(msg.sender, msg.sender, amount, data, "");
    }

    function operatorBurn(address account, uint256 amount, bytes calldata data, bytes calldata operatorData) external {
        require(isOperatorFor(msg.sender, account), "NOT_OPERATOR");
        _burn(msg.sender, account, amount, data, operatorData);
    }

    function _send(address operator, address from, address to, uint256 amount, bytes memory data, bytes memory operatorData, bool requireReceptionAck) internal {
        require(to != address(0), "BAD_TO");
        uint256 fromBal = _balanceOf[from];
        require(fromBal >= amount, "INSUFFICIENT");
        unchecked { _balanceOf[from] = fromBal - amount; }
        _balanceOf[to] += amount;

        emit Transfer(from, to, amount);
        
        if (data.length > 0 && isContract(to)) {
            IERC777Recipient(to).tokensReceived(operator, from, to, amount, data, operatorData);
        }
    }

    function _burn(address operator, address from, uint256 amount, bytes memory data, bytes memory operatorData) internal {
        uint256 fromBal = _balanceOf[from];
        require(fromBal >= amount, "INSUFFICIENT");
        unchecked { _balanceOf[from] = fromBal - amount; }
        _totalSupply -= amount;
        emit Transfer(from, address(0), amount);
    }

    function _mint(address account, uint256 amount, bytes memory userData, bytes memory operatorData) internal {
        _totalSupply += amount;
        _balanceOf[account] += amount;
        emit Transfer(address(0), account, amount);
    }

    function isContract(address account) internal view returns (bool) {
        uint256 size;
        assembly { size := extcodesize(account) }
        return size > 0;
    }
}


