// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./CrowdfundingStorage.sol";
import "./CrowdfundingTypes.sol";

contract CampaignManager is CrowdfundingStorage {
    
    function createCampaign(
        string memory _title,
        string memory _description,
        string memory _imageHash,
        CrowdfundingTypes.Category _category,
        uint256 _goalAmount,
        uint256 _durationDays,
        uint256 _minDonation
    ) external returns (uint256) {
        require(bytes(_title).length > 0, "Title required");
        require(_goalAmount > 0, "Goal must be greater than 0");
        require(_durationDays > 0, "Duration must be greater than 0");
        require(_minDonation > 0, "Min donation must be greater than 0");
        
        uint256 campaignId = campaignCounter;
        uint256 deadline = block.timestamp + (_durationDays * 1 days);
        
        campaigns[campaignId] = CrowdfundingTypes.Campaign({
            id: campaignId,
            creator: payable(msg.sender),
            title: _title,
            description: _description,
            imageHash: _imageHash,
            category: _category,
            goalAmount: _goalAmount,
            currentAmount: 0,
            deadline: deadline,
            minDonation: _minDonation,
            status: CrowdfundingTypes.CampaignStatus.Active,
            createdAt: block.timestamp,
            fundsWithdrawn: false,
            totalDonors: 0
        });
        
        campaignCounter++;
        totalCampaigns++;
        
        emit CampaignCreated(campaignId, msg.sender, _title, _goalAmount, deadline);
        
        return campaignId;
    }
    
    function getCampaign(uint256 _campaignId) 
        external 
        view 
        campaignExists(_campaignId) 
        returns (CrowdfundingTypes.Campaign memory) 
    {
        return campaigns[_campaignId];
    }
    
    function getAllCampaigns() external view returns (CrowdfundingTypes.Campaign[] memory) {
        CrowdfundingTypes.Campaign[] memory allCampaigns = new CrowdfundingTypes.Campaign[](campaignCounter);
        for (uint256 i = 0; i < campaignCounter; i++) {
            allCampaigns[i] = campaigns[i];
        }
        return allCampaigns;
    }
    
    function getCampaignsByCategory(CrowdfundingTypes.Category _category) 
        external 
        view 
        returns (CrowdfundingTypes.Campaign[] memory) 
    {
        uint256 count = 0;
        for (uint256 i = 0; i < campaignCounter; i++) {
            if (campaigns[i].category == _category) {
                count++;
            }
        }
        
        CrowdfundingTypes.Campaign[] memory categoryCampaigns = new CrowdfundingTypes.Campaign[](count);
        uint256 index = 0;
        for (uint256 i = 0; i < campaignCounter; i++) {
            if (campaigns[i].category == _category) {
                categoryCampaigns[index] = campaigns[i];
                index++;
            }
        }
        
        return categoryCampaigns;
    }
    
    function updateCampaignStatus(uint256 _campaignId) 
        public 
        campaignExists(_campaignId) 
        campaignEnded(_campaignId) 
    {
        CrowdfundingTypes.Campaign storage campaign = campaigns[_campaignId];
        
        if (campaign.status != CrowdfundingTypes.CampaignStatus.Active) {
            return;
        }
        
        if (campaign.currentAmount >= campaign.goalAmount) {
            campaign.status = CrowdfundingTypes.CampaignStatus.Successful;
            successfulCampaigns++;
            emit CampaignStatusUpdated(_campaignId, CrowdfundingTypes.CampaignStatus.Successful);
        } else {
            campaign.status = CrowdfundingTypes.CampaignStatus.Failed;
            emit CampaignStatusUpdated(_campaignId, CrowdfundingTypes.CampaignStatus.Failed);
        }
    }
}
