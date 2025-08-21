
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Crowdfunding {
    struct Campaign {
        address payable creator;
        uint goal;
        uint deadline;
        uint fundsRaised;
        bool withdrawn;
        mapping(address => uint) contributions;
    }

    uint public campaignCount;
    mapping(uint => Campaign) public campaigns;

    event CampaignCreated(uint campaignId, address creator, uint goal, uint deadline);
    event Funded(uint campaignId, address contributor, uint amount);
    event Withdrawn(uint campaignId, uint amount);
    event Refunded(uint campaignId, address contributor, uint amount);

    function createCampaign(uint _goal, uint _durationInDays) external {
        require(_goal > 0, "Goal must be greater than 0");
        require(_durationInDays > 0, "Duration must be greater than 0");

        campaignCount++;
        Campaign storage c = campaigns[campaignCount];
        c.creator = payable(msg.sender);
        c.goal = _goal;
        c.deadline = block.timestamp + (_durationInDays * 1 days);
        c.withdrawn = false;

        emit CampaignCreated(campaignCount, msg.sender, _goal, c.deadline);
    }

    function contribute(uint _campaignId) external payable {
        Campaign storage c = campaigns[_campaignId];
        require(block.timestamp < c.deadline, "Campaign has ended");
        require(msg.value > 0, "Contribution must be greater than 0");

        c.contributions[msg.sender] += msg.value;
        c.fundsRaised += msg.value;

        emit Funded(_campaignId, msg.sender, msg.value);
    }

    function withdraw(uint _campaignId) external {
        Campaign storage c = campaigns[_campaignId];
        require(msg.sender == c.creator, "Only creator can withdraw");
        require(block.timestamp >= c.deadline, "Campaign not ended");
        require(c.fundsRaised >= c.goal, "Goal not reached");
        require(!c.withdrawn, "Already withdrawn");

        c.withdrawn = true;
        uint amount = c.fundsRaised;
        c.creator.transfer(amount);

        emit Withdrawn(_campaignId, amount);
    }

    function refund(uint _campaignId) external {
        Campaign storage c = campaigns[_campaignId];
        require(block.timestamp >= c.deadline, "Campaign not ended");
        require(c.fundsRaised < c.goal, "Goal was met");

        uint contributed = c.contributions[msg.sender];
        require(contributed > 0, "No contributions");

        c.contributions[msg.sender] = 0;
        payable(msg.sender).transfer(contributed);

        emit Refunded(_campaignId, msg.sender, contributed);
    }
}
