// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/**
 * @title BanivanBank
 * @dev A simple banking contract with admin controls and basic banking logic.
 */
contract BanivanBank {
    address public immutable admin;
    uint256 public totalBankBalance;

    mapping(address => uint256) private balances;

    event Deposited(address indexed account, uint256 amount);
    event Withdrawn(address indexed account, uint256 amount);
    event Transferred(address indexed from, address indexed to, uint256 amount);

    error NotAdmin();
    error InsufficientBalance();
    error TransferFailed();
    error ZeroAmount();

    modifier onlyAdmin() {
        if (msg.sender != admin) revert NotAdmin();
        _;
    }

    constructor() {
        // Admin: 0x5B38Da6a701c568545dCfcB03FcB875f56beddC4
        admin = 0x5B38Da6a701c568545dCfcB03FcB875f56beddC4;
    }

    /**
     * @dev Deposit Ether into the bank.
     */
    function deposit() external payable {
        if (msg.value == 0) revert ZeroAmount();
        
        balances[msg.sender] += msg.value;
        totalBankBalance += msg.value;
        
        emit Deposited(msg.sender, msg.value);
    }

    /**
     * @dev Withdraw specific amount of Ether from the bank.
     * @param amount The amount of Ether to withdraw.
     */
    function withdraw(uint256 amount) external {
        if (amount == 0) revert ZeroAmount();
        if (balances[msg.sender] < amount) revert InsufficientBalance();

        balances[msg.sender] -= amount;
        totalBankBalance -= amount;

        (bool success, ) = msg.sender.call{value: amount}("");
        if (!success) revert TransferFailed();

        emit Withdrawn(msg.sender, amount);
    }

    /**
     * @dev Transfer funds between bank users.
     * @param to The recipient's address.
     * @param amount The amount of Ether to transfer.
     */
    function transferWithinBank(address to, uint256 amount) external {
        if (amount == 0) revert ZeroAmount();
        if (balances[msg.sender] < amount) revert InsufficientBalance();

        balances[msg.sender] -= amount;
        balances[to] += amount;

        emit Transferred(msg.sender, to, amount);
    }

    /**
     * @dev Get the balance of a specific account.
     * @param account The address of the account.
     */
    function getBalance(address account) external view returns (uint256) {
        return balances[account];
    }

    /**
     * @dev Emergency withdraw only for the admin.
     */
    function emergencyWithdraw() external onlyAdmin {
        uint256 balance = address(this).balance;
        (bool success, ) = admin.call{value: balance}("");
        if (!success) revert TransferFailed();
    }
}
