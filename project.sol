// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title WeddingGiftsChain
 * @dev A transparent blockchain-based wedding gift registry.
 * Guests can send ETH gifts directly to the couple, and all transactions are public.
 */
contract WeddingGiftsChain {
    address public couple;
    uint256 public totalGifts;
    mapping(address => uint256) public gifts;

    event GiftSent(address indexed guest, uint256 amount);
    event GiftsWithdrawn(address indexed couple, uint256 amount);

    constructor() {
        couple = msg.sender; // The contract deployer represents the wedding couple
    }

    /// @notice Send ETH gift to the couple
    function sendGift() external payable {
        require(msg.value > 0, "Gift must be greater than zero");
        gifts[msg.sender]+= msg.value;
        totalGifts += msg.value;
        emit GiftSent(msg.sender, msg.value);
    }

    /// @notice View the total ETH gifted so far
    function getGiftBalance() external view returns (uint256) {
        return address(this).balance;
    }

    /// @notice Withdraw all gifts (only couple)
    function withdrawGifts() external {
        require(msg.sender == couple, "Only the couple can withdraw gifts");
        uint256 balance = address(this).balance;
        require(balance > 0, "No gifts to withdraw");

        (bool success, ) = payable(couple).call{value: balance}("");
        require(success, "Transfer failed");

        emit GiftsWithdrawn(couple, balance);
    }
}

