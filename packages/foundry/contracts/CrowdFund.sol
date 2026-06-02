// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; // Do not change the solidity version as it negatively impacts submission grading

import "./FundingRecipient.sol";

contract CrowdFund {
    /////////////////
    /// Errors //////
    /////////////////

    error CrowdFund__NotOpenToWithdraw();
    error CrowdFund__WithdrawTransferFailed(address, uint256);
    error CrowdFund__TooEarlyToExecute(uint256, uint256);
    error CrowdFund__RecipientAlreadyFunded();
    // Errors go here...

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

    // Events go here...

    ///////////////////
    /// Modifiers /////
    ///////////////////

    modifier notCompleted() {
        if(fundingRecipient.completed()){
            revert CrowdFund__RecipientAlreadyFunded();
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
            revert CrowdFund__NotOpenToWithdraw();
        }
        uint256 balanceOwed = balances[msg.sender];
        balances[msg.sender] = 0;

        (bool success, ) = msg.sender.call{value: balanceOwed}("");
        if(!success){
            revert CrowdFund__WithdrawTransferFailed(msg.sender, balanceOwed);
        }

     }

    function execute() public  notCompleted{
        if(block.timestamp < deadline){
            revert CrowdFund__TooEarlyToExecute(block.timestamp, deadline);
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

    function timeLeft() public pure returns (uint256) {
        return 0;
    }
}
