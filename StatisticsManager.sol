// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ReviewRewardManager.sol";

contract StatisticsManager is ReviewRewardManager {
    
    function getPlatformStats() 
        external 
        view 
        returns (uint256 _totalCampaigns, uint256 _activeCampaigns, uint256 _successfulCampaigns, uint256 _totalRaised) 
    {
        uint256 activeCampaigns = 0;
        for (uint256 i = 0; i < campaignCounter; i++) {
            if (campaigns[i].status == CrowdfundingTypes.CampaignStatus.Active) {
                activeCampaigns++;
            }
        }
        
        return (totalCampaigns, activeCampaigns, successfulCampaigns, totalRaised);
    }
    
    function getCategoryStats(CrowdfundingTypes.Category _category) 
        external 
        view 
        returns (uint256 campaignCount, uint256 successCount, uint256 totalRaisedInCategory) 
    {
        for (uint256 i = 0; i < campaignCounter; i++) {
            if (campaigns[i].category == _category) {
                campaignCount++;
                totalRaisedInCategory += campaigns[i].currentAmount;
                if (campaigns[i].status == CrowdfundingTypes.CampaignStatus.Successful || 
                    campaigns[i].status == CrowdfundingTypes.CampaignStatus.Completed) {
                    successCount++;
                }
            }
        }
        
        return (campaignCount, successCount, totalRaisedInCategory);
    }
    
    function getTopCampaigns(uint256 _limit) 
        external 
        view 
        returns (CrowdfundingTypes.Campaign[] memory) 
    {
        require(_limit > 0 && _limit <= campaignCounter, "Invalid limit");
        
        CrowdfundingTypes.Campaign[] memory sortedCampaigns = new CrowdfundingTypes.Campaign[](campaignCounter);
        for (uint256 i = 0; i < campaignCounter; i++) {
            sortedCampaigns[i] = campaigns[i];
        }
        
        for (uint256 i = 0; i < campaignCounter; i++) {
            for (uint256 j = i + 1; j < campaignCounter; j++) {
                if (sortedCampaigns[i].currentAmount < sortedCampaigns[j].currentAmount) {
                    CrowdfundingTypes.Campaign memory temp = sortedCampaigns[i];
                    sortedCampaigns[i] = sortedCampaigns[j];
                    sortedCampaigns[j] = temp;
                }
            }
        }
        
        CrowdfundingTypes.Campaign[] memory topCampaigns = new CrowdfundingTypes.Campaign[](_limit);
        for (uint256 i = 0; i < _limit; i++) {
            topCampaigns[i] = sortedCampaigns[i];
        }
        
        return topCampaigns;
    }
}