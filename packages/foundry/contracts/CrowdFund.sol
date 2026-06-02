// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; // Do not change the solidity version as it negatively impacts submission grading

import "./FundingRecipient.sol";

contract CrowdFund {
    /////////////////
    /// Errors //////
    /////////////////

    error NotOpenToWithdraw();
    error WithdrawTransferFailed(address, uint256);
    error TooEarly(uint256, uint256);
    error RecipientAlreadyFunded();

    //////////////////////
    /// State Variables //
    //////////////////////

    bool public openToWithdraw;

    uint256 public deadline = block.timestamp + 2 hours;
    uint256 public constant THRESHOLD = 1 ether;

    mapping(address => uint256) public balances;

    FundingRecipient public fundingRecipient;

    ////////////////
    /// Events /////
    ////////////////

    event Contribution(address, uint256);

    ///////////////////
    /// Modifiers /////
    ///////////////////

    modifier notCompleted() {
        if(fundingRecipient.completed()){
            revert RecipientAlreadyFunded();
        }
        _;
    }

    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address fundingRecipientAddress) {
        fundingRecipient = FundingRecipient(fundingRecipientAddress);
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    function contribute() public payable notCompleted {
        balances[msg.sender] += msg.value;
        emit Contribution(msg.sender, msg.value);
    }

    function withdraw() public notCompleted {
        if(openToWithdraw != true){
            revert NotOpenToWithdraw();
        }
        uint256 balanceOwed = balances[msg.sender];
        balances[msg.sender] = 0;

        (bool success, ) = msg.sender.call{value: balanceOwed}("");
        if(!success){
            revert WithdrawTransferFailed(msg.sender, balanceOwed);
        }
    }

    function execute() public notCompleted {
        if(block.timestamp < deadline){
            revert TooEarly(block.timestamp, deadline);
        }
        if(address(this).balance >= THRESHOLD){
            fundingRecipient.complete{value: address(this).balance}();
        } else {
            openToWithdraw = true;
        }
    }

    receive() external payable {
        contribute();
    }

    ////////////////////////
    /// View Functions /////
    ////////////////////////

    function timeLeft() public view returns (uint256) {
        if(block.timestamp >= deadline) return 0;
        return deadline - block.timestamp;
    }
}