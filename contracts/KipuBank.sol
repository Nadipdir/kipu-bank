// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

// =================================================================================
//                               CUSTOM ERRORS
// =================================================================================

/// @dev Error emitted when a withdrawal exceeds the fixed limit per transaction.
error KipuBank__WithdrawalExceedsLimit(uint256 limit, uint256 withdrawalAttempt);

/// @dev Error emitted when the sender has insufficient funds for a withdrawal.
error KipuBank__InsufficientFunds(uint256 currentFunds, uint256 withdrawalAttempt);

/// @dev Error emitted when a deposit exceeds the bank's total capacity (bankCap).
error KipuBank__DepositExceedsBankCap(uint256 bankCap, uint256 currentBalance);

/// @dev Error emitted when the amount to deposit or withdraw is zero.
error KipuBank__ZeroAmount();

/// @dev Error emitted when a non-owner tries to execute an owner-only function.
error KipuBank__Unauthorized();

// =================================================================================
//                                   EVENTS
// =================================================================================

/// @dev Event emitted upon a successful ETH deposit.
/// @param sender The address that made the deposit.
/// @param amount The amount of ETH deposited (in Wei).
/// @param newBalance The updated user balance.
event DepositSuccessful(address indexed sender, uint256 amount, uint256 newBalance);

/// @dev Event emitted upon a successful ETH withdrawal.
/// @param recipient The address that received the funds.
/// @param amount The amount of ETH withdrawn (in Wei).
/// @param newBalance The updated user balance.
event WithdrawalSuccessful(address indexed recipient, uint256 amount, uint256 newBalance);

// =================================================================================
//                                   KipuBank Contract
// =================================================================================

contract KipuBank {
    // =============================================================================
    //                          STATE VARIABLES (STORAGE)
    // =============================================================================

    /// @notice Stores the address of the contract owner.
    address private s_owner;

    /// @notice A mapping tracking the balance (in Wei) of each user.
    mapping(address => uint256) private s_deposits;

    /// @notice Counter for the total number of deposits made to the contract.
    uint256 private s_totalDeposits;

    /// @notice Counter for the total number of withdrawals made from the contract.
    uint256 private s_totalWithdrawals;

    // =============================================================================
    //                          IMMUTABLE AND CONSTANT VARIABLES
    // =============================================================================

    /// @notice The maximum total ETH (in Wei) the bank can hold globally.
    /// @dev Set once in the constructor and cannot be changed.
    uint256 public immutable i_bankCap;

    /// @notice The maximum ETH (in Wei) a user can withdraw in a single transaction.
    /// @dev Set once in the constructor and cannot be changed.
    uint256 public immutable i_maxWithdrawalPerTx;

    // =============================================================================
    //                                  MODIFIERS
    // =============================================================================

    /// @dev Restricts access only to the contract owner.
    modifier onlyOwner() {
        if (msg.sender != s_owner) {
            revert KipuBank__Unauthorized();
        }
        _;
    }

    // =============================================================================
    //                                  CONSTRUCTOR
    // =============================================================================

    /// @notice KipuBank contract constructor.
    /// @dev Initializes the owner, the total bank capacity (`bankCap`), and the per-transaction withdrawal limit (`maxWithdrawalPerTx`).
    /// @param _bankCap The maximum deposit limit the bank can hold (in Wei).
    /// @param _maxWithdrawalPerTx The maximum limit per withdrawal transaction (in Wei).
    constructor(uint256 _bankCap, uint256 _maxWithdrawalPerTx) {
        s_owner = msg.sender;
        i_bankCap = _bankCap;
        i_maxWithdrawalPerTx = _maxWithdrawalPerTx;
    }

    // =============================================================================
    //                                  EXTERNAL FUNCTIONS
    // =============================================================================
    
    // (***NOTE: Moved deposit() here to ensure it's defined before receive()***)
    
    /// @notice Allows users to deposit native tokens (ETH) into their personal vault.
    /// @dev The function is `payable` to receive ETH. Follows the checks-effects-interactions pattern.
    function deposit() public payable { // Changed to public to allow internal call from receive()
        // CHECKS: Input and state validation.
        if (msg.value == 0) {
            revert KipuBank__ZeroAmount();
        }
        
        // Check if the current balance PLUS the new deposit exceeds the bank's capacity.
        if (address(this).balance + msg.value > i_bankCap) {
             revert KipuBank__DepositExceedsBankCap(i_bankCap, address(this).balance + msg.value);
        }

        // EFFECTS: State modification.
        s_deposits[msg.sender] += msg.value;
        s_totalDeposits++;

        // INTERACTIONS: External interaction (event).
        emit DepositSuccessful(msg.sender, msg.value, s_deposits[msg.sender]);
    }


    /// @notice Allows users to withdraw funds from their vault.
    /// @dev Applies the fixed limit per transaction (`i_maxWithdrawalPerTx`) and follows the checks-effects-interactions pattern.
    /// @param _amount The amount of ETH (in Wei) the user wishes to withdraw.
    function withdraw(uint256 _amount) external {
        // CHECKS: Input and state validation.
        if (_amount == 0) {
            revert KipuBank__ZeroAmount();
        }
        if (_amount > i_maxWithdrawalPerTx) {
            revert KipuBank__WithdrawalExceedsLimit(i_maxWithdrawalPerTx, _amount);
        }
        if (s_deposits[msg.sender] < _amount) {
            revert KipuBank__InsufficientFunds(s_deposits[msg.sender], _amount);
        }

        // EFFECTS: State modification (Crucial: Update state BEFORE interaction).
        s_deposits[msg.sender] -= _amount;
        s_totalWithdrawals++;

        // INTERACTIONS: Secure Ether transfer.
        (bool success, ) = msg.sender.call{value: _amount}("");
        if (!success) {
            revert();
        }

        // INTERACTIONS (2): Event.
        emit WithdrawalSuccessful(msg.sender, _amount, s_deposits[msg.sender]);
    }

    // =============================================================================
    //                                  VIEW FUNCTIONS (EXTERNAL VIEW)
    // =============================================================================

    /// @notice Returns the current balance of a user in the contract.
    /// @param _user The address of the user whose balance is being queried.
    /// @return The user's balance in Wei.
    function getBalance(address _user) external view returns (uint256) {
        return s_deposits[_user];
    }

    /// @notice Returns the total count of all successful deposits.
    /// @return The total deposit counter.
    function getTotalDeposits() external view returns (uint256) {
        return s_totalDeposits;
    }

    /// @notice Returns the total count of all successful withdrawals.
    /// @return The total withdrawal counter.
    function getTotalWithdrawals() external view returns (uint256) {
        return s_totalWithdrawals;
    }

    // =============================================================================
    //                                  PRIVATE FUNCTION
    // =============================================================================

    /// @notice Private internal function for critical or auxiliary logic.
    /// @dev Only accessible within this contract. Serves as an example of a private function.
    /// @param _possibleOwner The address to check against the owner.
    /// @return Always returns `true` if the address matches the owner.
    function _isOwner(address _possibleOwner) private view returns (bool) {
        return _possibleOwner == s_owner;
    }

    // =============================================================================
    //                                  RECEIVE FUNCTION
    // =============================================================================

    /// @dev The receive function is executed on plain ETH transfers to the contract.
    /// It delegates the logic to the `deposit` function to ensure checks and events are triggered.
    receive() external payable {
        deposit();
    }
}