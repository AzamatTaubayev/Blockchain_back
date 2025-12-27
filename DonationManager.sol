// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./CampaignManager.sol";

contract DonationManager is CampaignManager {
    
    function donate(uint256 _campaignId) 
        external 
        payable 
        campaignExists(_campaignId) 
        campaignActive(_campaignId) 
    {
        CrowdfundingTypes.Campaign storage campaign = campaigns[_campaignId];
        require(msg.value >= campaign.minDonation, "Below minimum donation");
        
        if (donorContributions[_campaignId][msg.sender] == 0) {
            campaign.totalDonors++;
        }
        
        campaign.currentAmount += msg.value;
        donorContributions[_campaignId][msg.sender] += msg.value;
        totalRaised += msg.value;
        
        campaignDonations[_campaignId].push(CrowdfundingTypes.Donation({
            donor: msg.sender,
            amount: msg.value,
            timestamp: block.timestamp
        }));
        
        emit DonationReceived(_campaignId, msg.sender, msg.value);
        
        if (campaign.currentAmount >= campaign.goalAmount) {
            campaign.status = CrowdfundingTypes.CampaignStatus.Successful;
            successfulCampaigns++;
            emit CampaignStatusUpdated(_campaignId, CrowdfundingTypes.CampaignStatus.Successful);
        }
    }
    
    function refund(uint256 _campaignId) 
        external 
        campaignExists(_campaignId) 
        hasDonated(_campaignId) 
    {
        CrowdfundingTypes.Campaign storage campaign = campaigns[_campaignId];
        
        if (block.timestamp >= campaign.deadline && campaign.status == CrowdfundingTypes.CampaignStatus.Active) {
            updateCampaignStatus(_campaignId);
        }
        
        require(campaign.status == CrowdfundingTypes.CampaignStatus.Failed, "Campaign not failed");
        
        uint256 amount = donorContributions[_campaignId][msg.sender];
        require(amount > 0, "No contribution found");
        
        donorContributions[_campaignId][msg.sender] = 0;
        campaign.currentAmount -= amount;
        
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Refund failed");
        
        emit RefundIssued(_campaignId, msg.sender, amount);
    }
    
    function getCampaignDonations(uint256 _campaignId) 
        external 
        view 
        campaignExists(_campaignId) 
        returns (CrowdfundingTypes.Donation[] memory) 
    {
        return campaignDonations[_campaignId];
    }
    
    function getDonorContribution(uint256 _campaignId, address _donor) 
        external 
        view 
        campaignExists(_campaignId) 
        returns (uint256) 
    {
        return donorContributions[_campaignId][_donor];
    }
}