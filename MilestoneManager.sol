// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./DonationManager.sol";

contract MilestoneManager is DonationManager {
    
    function addMilestone(
        uint256 _campaignId,
        string memory _title,
        string memory _description,
        uint256 _percentage,
        uint256 _durationDays
    ) 
        external 
        campaignExists(_campaignId) 
        onlyCampaignCreator(_campaignId) 
    {
        require(campaigns[_campaignId].status == CrowdfundingTypes.CampaignStatus.Active, "Campaign not active");
        require(_percentage > 0 && _percentage <= 100, "Invalid percentage");
        require(campaignMilestones[_campaignId].length < 5, "Max 5 milestones");
        
        if (campaignMilestones[_campaignId].length == 0) {
            require(_percentage <= 40, "First milestone cannot exceed 40%");
        }
        
        uint256 totalPercentage = 0;
        for (uint256 i = 0; i < campaignMilestones[_campaignId].length; i++) {
            totalPercentage += campaignMilestones[_campaignId][i].percentage;
        }
        totalPercentage += _percentage;
        require(totalPercentage <= 100, "Total percentage exceeds 100%");
        
        uint256 targetDate = block.timestamp + (_durationDays * 1 days);
        
        campaignMilestones[_campaignId].push(CrowdfundingTypes.Milestone({
            title: _title,
            description: _description,
            percentage: _percentage,
            targetDate: targetDate,
            completed: false,
            approved: false,
            votesFor: 0,
            votesAgainst: 0
        }));
        
        emit MilestoneAdded(_campaignId, campaignMilestones[_campaignId].length - 1, _title);
    }
    
    function voteForMilestone(
        uint256 _campaignId,
        uint256 _milestoneIndex,
        bool _approve
    ) 
        external 
        campaignExists(_campaignId) 
        hasDonated(_campaignId) 
    {
        require(_milestoneIndex < campaignMilestones[_campaignId].length, "Invalid milestone");
        require(!milestoneVotes[_campaignId][_milestoneIndex][msg.sender], "Already voted");
        
        CrowdfundingTypes.Milestone storage milestone = campaignMilestones[_campaignId][_milestoneIndex];
        require(!milestone.approved, "Already approved");
        
        uint256 voterWeight = donorContributions[_campaignId][msg.sender];
        milestoneVotes[_campaignId][_milestoneIndex][msg.sender] = true;
        
        if (_approve) {
            milestone.votesFor += voterWeight;
        } else {
            milestone.votesAgainst += voterWeight;
        }
        
        emit MilestoneVoted(_campaignId, _milestoneIndex, msg.sender, _approve);
        
        CrowdfundingTypes.Campaign storage campaign = campaigns[_campaignId];
        uint256 totalVotes = milestone.votesFor + milestone.votesAgainst;
        
        if (totalVotes >= campaign.currentAmount / 2 && milestone.votesFor > milestone.votesAgainst) {
            milestone.approved = true;
            emit MilestoneApproved(_campaignId, _milestoneIndex);
        }
    }
    
    function withdrawMilestone(uint256 _campaignId, uint256 _milestoneIndex) 
        external 
        campaignExists(_campaignId) 
        onlyCampaignCreator(_campaignId) 
    {
        CrowdfundingTypes.Campaign storage campaign = campaigns[_campaignId];
        require(campaign.status == CrowdfundingTypes.CampaignStatus.Successful, "Campaign not successful");
        
        CrowdfundingTypes.Milestone storage milestone = campaignMilestones[_campaignId][_milestoneIndex];
        require(!milestone.completed, "Already withdrawn");
        
        if (_milestoneIndex > 0) {
            require(milestone.approved, "Milestone not approved by donors");
        }
        
        milestone.completed = true;
        
        uint256 amount = (campaign.goalAmount * milestone.percentage) / 100;
        
        (bool success, ) = campaign.creator.call{value: amount}("");
        require(success, "Withdrawal failed");
        
        emit FundsWithdrawn(_campaignId, campaign.creator, amount);
    }
    
    function getCampaignMilestones(uint256 _campaignId) 
        external 
        view 
        campaignExists(_campaignId) 
        returns (CrowdfundingTypes.Milestone[] memory) 
    {
        return campaignMilestones[_campaignId];
    }
    
    function withdrawFunds(uint256 _campaignId) 
        external 
        campaignExists(_campaignId) 
        onlyCampaignCreator(_campaignId) 
    {
        CrowdfundingTypes.Campaign storage campaign = campaigns[_campaignId];
        
        if (block.timestamp >= campaign.deadline && campaign.status == CrowdfundingTypes.CampaignStatus.Active) {
            updateCampaignStatus(_campaignId);
        }
        
        require(campaign.status == CrowdfundingTypes.CampaignStatus.Successful, "Campaign not successful");
        require(!campaign.fundsWithdrawn, "Funds already withdrawn");
        require(campaignMilestones[_campaignId].length == 0, "Use milestone withdrawal");
        
        campaign.fundsWithdrawn = true;
        campaign.status = CrowdfundingTypes.CampaignStatus.Completed;
        
        uint256 amount = campaign.currentAmount;
        
        (bool success, ) = campaign.creator.call{value: amount}("");
        require(success, "Withdrawal failed");
        
        emit FundsWithdrawn(_campaignId, campaign.creator, amount);
        emit CampaignStatusUpdated(_campaignId, CrowdfundingTypes.CampaignStatus.Completed);
    }
}