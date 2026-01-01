# Re-entrancy

**Goal: Drain all assets from the target contract.**

## Vulnerable Code

```solidity
function withdraw(uint256 _amount) public {
        if (balances[msg.sender] >= _amount) {
            (bool result, ) = msg.sender.call{value: _amount}("");
            if (result) {
                _amount;
            }
            balances[msg.sender] -= _amount;
        }
    }
```

## Attack Strategy

- The `withdraw()` function violates the **CEI (Checks-Effects-Interactions)** pattern by interacting with an external address (the caller) before updating the internal state (`balances[msg.sender]`).
- When `msg.sender.call` is executed, control is handed over to the calling contract's `fallback` or `receive` function.
- A malicious contract can re-enter the `withdraw()` function within its fallback. Since the balance has not yet been decremented, the requirement `balances[msg.sender] >= _amount` still passes, allowing for multiple withdrawals in a single transaction until the target contract's balance is exhausted.

## Prevention Measures

- **Always follow the CEI (Checks-Effects-Interactions) pattern**: Update state variables (Effects) before making external calls (Interactions).
- **Use Reentrancy Guards**: Implement a `nonReentrant` modifier (e.g., from OpenZeppelin's `ReentrancyGuard`) to prevent recursive calls.
- **Use `transfer()` or `send()` (with caution)**: These functions have a fixed gas limit of 2300, which is usually not enough for complex re-entrancy, though `call()` is generally preferred for modern standards with careful logic.

## Practical Reflections

### 1. How to check the target contract's balance?
Use the built-in property: `address(target).balance`.

### 2. Gas estimation for Re-entrancy attacks
Re-entrancy requires multiple recursive calls. If the gas limit is hit, the entire transaction will revert, neutralizing the attack.

- **Should you manually set the gas limit?**
  Yes, it is highly recommended. While Foundry simulates the exact EVM bytecode and gives a baseline estimate, several factors introduce uncertainty:
    - **Accuracy**: Foundry provides a very close estimate for the current state.
    - **Uncertainty**:
        - **Chain State Flux**: If the target contract's balance changes between your simulation and the actual broadcast, the number of required recursions will change, potentially causing an out-of-gas error.
        - **Gas Limit Trap**: Deep recursion consumes gas linearly. Very high deep recursion might even hit the **Block Gas Limit**.
    - **Setting Basis**: When broadcasting, set `--gas-limit` to **10-20% higher** than the estimated value (or 1.2x) to handle network fluctuations.
        - **Prefer Command Line Parameters**: Use `--gas-limit` in the CLI as it's more flexible.
        - **Code-level logic**: Only use `target.call{gas: ...}` in Solidity if you need to dynamically cap the gas for specific sub-calls.

### 3. How to estimate gas?
- **Automatic Simulation**: Run `forge script` without the `--broadcast` flag. Foundry will output the `Estimated total gas used`.
- **Manual Tool**: Use `cast estimate` for a specific transaction:
  ```bash
  cast estimate <CONTRACT_ADDRESS> "attack()" --rpc-url $SEPOLIA_RPC_URL
  ```

## Level Code

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.6.12;

import "openzeppelin-contracts-06/math/SafeMath.sol";

contract Reentrance {
    using SafeMath for uint256;

    mapping(address => uint256) public balances;

    function donate(address _to) public payable {
        balances[_to] = balances[_to].add(msg.value);
    }

    function balanceOf(address _who) public view returns (uint256 balance) {
        return balances[_who];
    }

    function withdraw(uint256 _amount) public {
        if (balances[msg.sender] >= _amount) {
            (bool result, ) = msg.sender.call{value: _amount}("");
            if (result) {
                _amount;
            }
            balances[msg.sender] -= _amount;
        }
    }

    receive() external payable {}
}
```
