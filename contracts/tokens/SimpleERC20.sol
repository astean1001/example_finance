// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

contract SimpleERC20 {
    string public name;
    string public symbol;
    uint8  public immutable _decimals;
    uint256 public totalSupply;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor(string memory n, string memory s, uint8 d, uint256 initial) {
        name = n; symbol = s; _decimals = d;
        _mint(msg.sender, initial);
    }

    function decimals() external view returns (uint8) { return _decimals; }

    function _mint(address to, uint256 amt) internal {
        totalSupply += amt;
        balanceOf[to] += amt;
        emit Transfer(address(0), to, amt);
    }

    function transfer(address to, uint256 amt) external returns (bool) {
        require(balanceOf[msg.sender] >= amt, "INSUFFICIENT");
        unchecked { balanceOf[msg.sender] -= amt; }
        balanceOf[to] += amt;
        emit Transfer(msg.sender, to, amt);
        return true;
    }

    function approve(address spender, uint256 amt) external returns (bool) {
        allowance[msg.sender][spender] = amt;
        emit Approval(msg.sender, spender, amt);
        return true;
    }

    function transferFrom(address from, address to, uint256 amt) external returns (bool) {
        require(balanceOf[from] >= amt, "INSUFFICIENT_FROM");
        uint256 allowed = allowance[from][msg.sender];
        require(allowed >= amt, "NO_ALLOW");
        unchecked {
            allowance[from][msg.sender] = allowed - amt;
            balanceOf[from] -= amt;
        }
        balanceOf[to] += amt;
        emit Transfer(from, to, amt);
        return true;
    }
}


