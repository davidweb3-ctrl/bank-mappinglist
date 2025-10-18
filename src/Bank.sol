// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title Bank
 * @dev A contract that manages user deposits with a linked list structure for Top10 users
 * @notice Users can deposit ETH and the contract maintains a sorted list of top depositors
 */
contract Bank {
    // Core data structures
    address constant GUARD = address(0);
    mapping(address => uint256) public _balances;
    mapping(address => address) private _nextUser;
    uint256 public totalUsers;

    // Events
    event Deposit(
        address indexed user,
        uint256 amount,
        uint256 newBalance
    );
    event Withdrawal(address indexed user, uint256 amount, uint256 newBalance);
    event UserInserted(address prevUser, address indexed user);
    event UserRemoved(address indexed user);

    constructor() {
        _nextUser[GUARD] = GUARD;
    }

    /**
     * @dev Deposit ETH to the bank
     * @notice The contract automatically handles positioning in the sorted list
     */
    function deposit() external payable {
        require(msg.value > 0, "Deposit amount must be greater than 0");

        uint256 newBalance = _balances[msg.sender] + msg.value;
        bool isExistUser = _exist(msg.sender);
        
        // Update user balance
        _balances[msg.sender] = newBalance;
         
        // If user not already exists, increase total users
        if (isExistUser) {
            _moveToCorrectPosition(msg.sender, newBalance);
        }else{
            // Find the correct position to insert the user
            address insertPrev = _findInsertPosition(newBalance);   
            _insertUser(insertPrev, msg.sender);
            totalUsers++;
        }

        emit Deposit( msg.sender, msg.value, newBalance);
    }

    /**
     * @dev Withdraw ETH from the bank
     * @param amount The amount to withdraw
     */
    function withdraw(uint256 amount) external {
        require(amount > 0, "Withdrawal amount must be greater than 0");
        require(_exist(msg.sender),"User must exist");
        require(_balances[msg.sender] >= amount, "Insufficient balance");

        uint256 newBalance = _balances[msg.sender] - amount;
        
        // Update balance
        _balances[msg.sender] = newBalance;
        
        // Transfer ETH to user
        payable(msg.sender).transfer(amount);

        
        // If balance is still > 0, reinsert user in correct position
        if (newBalance > 0) {
            _moveToCorrectPosition( msg.sender, newBalance);
        } else {
            // Find the actual previous user
            address prev = _findPrevUser(msg.sender);
            _removeUser(prev, msg.sender);
            totalUsers--;
        }

        emit Withdrawal(msg.sender, amount, newBalance);
    }

    /**
     * @dev Get the top 10 users with their balances
     * @return topUsers Array of addresses of top 10 users
     * @return topBalances Array of corresponding balances
     */
    function getTop10()
        external
        view
        returns (address[10] memory topUsers, uint256[10] memory topBalances)
    {
        address current = _getNextUser(GUARD);
        uint256 count = 0;

        while (current != address(0) && count < 10) {
            topUsers[count] = current;
            topBalances[count] = _balances[current];
            current = _getNextUser(current);
            count++;
        }

        return (topUsers, topBalances);
    }

    /**
     * @dev Get all users in the linked list
     * @return users Array of all user addresses in order
     * @return userBalances Array of corresponding balances
     */
    function getAllUsers()
        external
        view
        returns (address[] memory users, uint256[] memory userBalances)
    {
        // Create arrays with the correct size
        users = new address[](totalUsers);
        userBalances = new uint256[](totalUsers);

        // Fill the arrays
        address current = _getNextUser(GUARD);
        uint256 index = 0;
        while (current != address(0) && index < totalUsers) {
            users[index] = current;
            userBalances[index] = _balances[current];
            current = _getNextUser(current);
            index++;
        }

        return (users, userBalances);
    }


    /**
     * @dev Internal function to move a user to the correct position
     * @param user The user address to move to the correct position
     * @param newBalance The new balance of the user
     */
    function _moveToCorrectPosition(address user, uint256 newBalance) internal {
        address oldPrev = _findPrevUser(user);
        _removeUser(oldPrev,user);
        address newPrev = _findInsertPosition(newBalance);
        _insertUser(newPrev, user);

    }

    /**
     * @dev Internal function to check if a user exists
     * @param user The user address
     * @return True if the user exists, false otherwise
     */
    function _exist(address user) internal view returns (bool) {
        return _balances[user] > 0;
    }

    /**
     * @dev Internal function to find the previous user of a given user in the linked list
     * @param user The user address to find the previous user for
     * @return The address of the previous user, or GUARD if user is at the head
     */
    function _findPrevUser(address user) internal view returns (address) {
        address prev = GUARD;
        address current = _getNextUser(GUARD);
        
        while (current != address(0)) {
            if (current == user) {
                return prev;
            }
            prev = current;
            current = _getNextUser(current);
        }
        
        // User not found in the list
        return address(0);
    }

    /**
     * @dev Internal function to find the correct position to insert a user based on balance
     * @param balance The balance of the user to insert
     * @return The address of the user who should come before the new user
     */
    function _findInsertPosition(uint256 balance) internal view returns (address) {
        address prev = GUARD;
        address current = _getNextUser(GUARD);
        
        // Find the first user with balance less than the new balance
        while (current != address(0) && _balances[current] >= balance) {
            prev = current;
            current = _getNextUser(current);
        }
        
        return prev;
    }

    /**
     * @dev Internal function to get the next user in the linked list
     * @param user The current user address
     * @return The next user address in the linked list
     */
    function _getNextUser(address user) internal view returns (address) {
        return _nextUser[user];
    }


    /**
     * @dev Internal function to insert a user in the correct position
     * @param user The user to insert
     * @param prev The user who should come before this user
     */
    function _insertUser(address prev, address user) internal {
        // Insert after the specified previous user
        _nextUser[user] = _nextUser[prev];
        _nextUser[prev] = user;

        emit UserInserted(prev, user);
    }

    /**
     * @dev Internal function to remove a user from the list
     * @param prev The previous user in the linked list
     * @param user The user to remove
     */
    function _removeUser(address prev, address user) internal {
        if (_nextUser[prev] == user) {
            _nextUser[prev] = _nextUser[user];
            _nextUser[user] = address(0);

            emit UserRemoved(user);
        }
    }

    /**
     * @dev Get the total number of users
     * @return The total number of users with deposits
     */
    function getTotalUsers() external view returns (uint256) {
        return totalUsers;
    }

    /**
     * @dev Public function to find the previous user (for testing)
     * @param user The user address to find the previous user for
     * @return The address of the previous user, or GUARD if user is at the head
     */
    function findPrevUser(address user) external view returns (address) {
        return _findPrevUser(user);
    }

    /**
     * @dev Public function to find the correct insert position (for testing)
     * @param balance The balance of the user to insert
     * @return The address of the user who should come before the new user
     */
    function findInsertPosition(uint256 balance) external view returns (address) {
        return _findInsertPosition(balance);
    }
}
