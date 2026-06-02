//SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { FundingRecipient } from "./FundingRecipient.sol";

contract CrowdFunding {

        
    /*//////////////////////////////////////////////////////////////
                                 EVENTS
    //////////////////////////////////////////////////////////////*/

    event Contribution(address, uint256);
    event Withdrawal(address, uint256);

    uint256 public constant MIN_CONTRIBUTION = 1 ether;
    uint256 public immutable i_deadline = block.timestamp + 30 seconds;
    uint256 public constant threshold = 1 ether;

    bool public openToWithdraw;


    error CrowdFunding__InsufficientContribution();
    error CrowdFunding__DeadlinePassed();
    error CrowdFunding__NotOpenToWithdraw();
    error CrowdFunding__WithdrawTransferFailed(address, uint256);
    error CrowdFunding__TooEarlyToExecute(uint256, uint256);

    mapping(address => uint256) public balances;

    function contribute() public payable{

        if(msg.value < MIN_CONTRIBUTION){
            revert CrowdFunding__InsufficientContribution();
        }

        if(block.timestamp < i_deadline){
            revert CrowdFunding__DeadlinePassed();
        }
        
        balances[msg.sender] += msg.value;
        emit Contribution(msg.sender, msg.value);
        
    }

    function withdraw() public {

        if(openToWithdraw != true){
            revert CrowdFunding__NotOpenToWithdraw();
        }
         
        uint256 balanceOwed = balances[msg.sender];
        balances[msg.sender] = 0;

        (bool success, ) = msg.sender.call{value: balanceOwed}("");
        if(!success){
            revert CrowdFunding__WithdrawTransferFailed(msg.sender, balanceOwed);
        }
        emit Withdrawal(msg.sender, balanceOwed);
    }

    function execute() public {
        if(block.timestamp < i_deadline){
            revert CrowdFunding__TooEarlyToExecute(block.timestamp, i_deadline);
        }

        if(address(this).balance >= threshold){
            fundingRecipient.complete{value: address(this).balance}();

        }else{
            openToWithdraw = true;
        }
    }

    receive() external payable{
        contrubute();
    }

}