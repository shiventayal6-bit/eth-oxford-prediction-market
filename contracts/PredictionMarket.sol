// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/*
 Simple ETH Oxford hackathon prototype:
 A basic prediction market with two outcomes.
*/

contract PredictionMarket {
    string public question;
    address public creator;

    uint public yesPool;
    uint public noPool;
    bool public resolved;
    bool public outcomeYes;

    mapping(address => uint) public yesBets;
    mapping(address => uint) public noBets;

    constructor(string memory _question) {
        question = _question;
        creator = msg.sender;
    }

    function betYes() external payable {
        require(!resolved, "Market resolved");
        yesBets[msg.sender] += msg.value;
        yesPool += msg.value;
    }

    function betNo() external payable {
        require(!resolved, "Market resolved");
        noBets[msg.sender] += msg.value;
        noPool += msg.value;
    }

    function resolve(bool _outcomeYes) external {
        require(msg.sender == creator, "Only creator");
        require(!resolved, "Already resolved");
        resolved = true;
        outcomeYes = _outcomeYes;
    }

    function claim() external {
        require(resolved, "Not resolved");

        uint payout;
        if (outcomeYes) {
            payout = (yesBets[msg.sender] * (yesPool + noPool)) / yesPool;
            yesBets[msg.sender] = 0;
        } else {
            payout = (noBets[msg.sender] * (yesPool + noPool)) / noPool;
            noBets[msg.sender] = 0;
        }

        payable(msg.sender).transfer(payout);
    }
}


