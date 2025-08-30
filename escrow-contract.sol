// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Escrow Agreement (Legal Replica)
/// @notice Implements the core terms of a legal Escrow Agreement in Solidity.
contract EscrowAgreement {
    address public depositor;      // THE PARTY DESIGNATED TO MAKE THE ESCROW DEPOSIT
    address public beneficiary;    // THE PARTY ENTITLED TO RECEIVE THE ESCROWED FUNDS UPON CONDITIONS
    address public escrowAgent;    // ESCROW AGENT, THE NEUTRAL THIRD PARTY CONTROLLING RELEASE
    uint public releaseTime;       // SPECIFIED TIME AFTER WHICH FUNDS MAY BE RELEASED UNILATERALLY
    uint public fee;               // ESCROW AGENT’S FEE FOR SERVICES RENDERED

    event Deposited(address indexed from, uint amount);     // RECORD OF ESCROW DEPOSIT MADE BY DEPOSITOR
    event Released(address indexed to, uint amount);        // RECORD OF ESCROWED FUNDS RELEASED TO BENEFICIARY
    event FeePaid(address indexed agent, uint amount);      // RECORD OF FEE PAYMENT TO ESCROW AGENT

    constructor(
        address _beneficiary,
        address _escrowAgent,
        uint _releaseTime,
        uint _fee
    ) payable {
        depositor = msg.sender;
        beneficiary = _beneficiary;
        escrowAgent = _escrowAgent;
        releaseTime = _releaseTime;
        fee = _fee;
    }

    /// @notice ONLY THE DESIGNATED DEPOSITOR MAY MAKE ADDITIONAL ESCROW DEPOSITS
    function deposit() external payable {
        require(msg.sender == depositor, "Only depositor may deposit");
        emit Deposited(msg.sender, msg.value);
    }

    /// @notice ESCROW AGENT MAY AUTHORIZE RELEASE, OR FUNDS RELEASE AFTER SPECIFIED TIME
    function release() external {
        require(
            msg.sender == escrowAgent || block.timestamp >= releaseTime,
            "Not authorized to release"
        );

        uint balance = address(this).balance;
        uint agentFee = fee;
        uint payout = balance - agentFee;

        if (agentFee > 0) {
            payable(escrowAgent).transfer(agentFee);
            emit FeePaid(escrowAgent, agentFee);
        }

        payable(beneficiary).transfer(payout);
        emit Released(beneficiary, payout);
    }

    /// @notice ALLOWS ANYONE TO VIEW CURRENT ESCROW BALANCE HELD IN THE CONTRACT
    function getBalance() external view returns (uint) {
        return address(this).balance;
    }
}
