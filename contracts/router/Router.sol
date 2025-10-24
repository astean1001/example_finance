// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

contract Router {
    address public owner;
    mapping(string => bool) public blockedSubstr;

    event Exec(address indexed target, string func, bytes data, bytes result);

    constructor() { owner = msg.sender; }

    function setBlocked(string calldata s, bool b) external {
        require(msg.sender == owner, "NOT_OWNER");
        blockedSubstr[s] = b;
    }

    function exec(
        address target,
        string calldata funcName,
        string[] calldata types_,
        bytes[] calldata args
    ) external returns (bytes memory) {
        bytes memory sig = abi.encodePacked(funcName, "(");
        for (uint i = 0; i < types_.length; i++) {
            sig = abi.encodePacked(sig, types_[i]);
            if (i + 1 < types_.length) sig = abi.encodePacked(sig, ",");
        }
        sig = abi.encodePacked(sig, ")");

        if (_contains(bytes(funcName), bytes("set")) || _contains(bytes(funcName), bytes("emergency"))) {
                revert("FORBIDDEN");
        }

        bytes4 sel = bytes4(keccak256(sig));
        bytes memory callData = abi.encodePacked(sel);
        for (uint i = 0; i < args.length; i++) callData = abi.encodePacked(callData, args[i]);

        (bool ok, bytes memory ret) = target.call(callData);
        require(ok, "CALL_FAIL");
        emit Exec(target, funcName, callData, ret);
        return ret;
    }

    function _contains(bytes memory s, bytes memory sub) internal pure returns (bool) {
        if (sub.length == 0 || sub.length > s.length) return false;
        for (uint i = 0; i + sub.length <= s.length; i++) {
            bool m = true;
            for (uint j = 0; j < sub.length; j++) {
                if (s[i+j] != sub[j]) { m = false; break; }
            }
            if (m) return true;
        }
        return false;
    }
}


