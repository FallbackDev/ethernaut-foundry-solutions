//SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import {Script, console} from "forge-std/Script.sol";
import "../../src/Denial/AttackDenial.sol";
import "../../src/Denial/Denial.sol";

contract DeployAttackDenial is Script {
    function run() public {
        //replace with your instance address
        address payable denialAddress = payable(
            0xf436A5ccCb44E9D4C20D7E680E45A9F34fbe3EfF
        );

        vm.startBroadcast();

        new AttackDenial(denialAddress);

        vm.stopBroadcast();
    }
}
