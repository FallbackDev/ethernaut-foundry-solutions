# King

## 1. The Vulnerability
- **Reliance on `transfer()`:** The contract uses `payable(king).transfer(msg.value)` to refund the previous king. If this execution fails, the entire transaction reverts.
- **DoS Attack:** Unlike EOAs, a smart contract can refuse to receive ETH. By deploying a malicious contract that does not accept ETH (reverts in `receive()`), we can become the King.
- **Locking the Throne:** Once our malicious contract is King, no one can displace it. Any attempt to send a higher value will trigger a refund to us, which we will revert, causing the new King's transaction to fail.

<details>
<summary>🇨🇳 点击查看中文分析 (Chinese Analysis)</summary>

- **依赖 `transfer()`：** 合约使用 `transfer` 函数退还资金。如果转账失败，整个交易回滚。
- **DoS 攻击：** EOA 账户总是能接收 ETH。我们需要部署一个恶意合约抢占王位，并让该合约在收到 ETH 时报错（revert）。
- **锁死王位：** 一旦我们的合约成为 King，没人能把它挤下去。任何试图出更高价的人都会触发向我们退款的操作，而我们的合约会拒绝收款，导致对方的交易失败。
</details>

## 2. The Solution (Script)
I created an attack contract "script/King/DeployAcctackKing.s.sol" using `forge script`.

## 3. Key Takeaway
- **Avoid "Push" Payments:** Sending ETH to arbitrary addresses is dangerous.
- **Use "Pull" Pattern:** Always let users withdraw funds themselves (withdraw pattern) instead of sending funds to them automatically.