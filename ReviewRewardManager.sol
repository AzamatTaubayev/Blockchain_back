// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./MilestoneManager.sol";

contract ReviewRewardManager is MilestoneManager {
    
    // Reviews
    function addReview(uint256 _campaignId, uint256 _rating, string memory _comment) 
        external 
        campaignExists(_campaignId) 
        hasDonated(_campaignId) 
    {
        CrowdfundingTypes.Campaign storage campaign = campaigns[_campaignId];
        require(
            campaign.status == CrowdfundingTypes.CampaignStatus.Successful || 
            campaign.status == CrowdfundingTypes.CampaignStatus.Completed ||
            campaign.status == CrowdfundingTypes.CampaignStatus.Failed,
            "Campaign not ended"
        );
        require(_rating >= 1 && _rating <= 5, "Rating must be 1-5");
        require(!hasReviewed[_campaignId][msg.sender], "Already reviewed");
        
        hasReviewed[_campaignId][msg.sender] = true;
        
        campaignReviews[_campaignId].push(CrowdfundingTypes.Review({
            reviewer: msg.sender,
            rating: _rating,
            comment: _comment,
            timestamp: block.timestamp
        }));
        
        emit ReviewAdded(_campaignId, msg.sender, _rating);
    }
    
    function getCampaignReviews(uint256 _campaignId) 
        external 
        view 
        campaignExists(_campaignId) 
        returns (CrowdfundingTypes.Review[] memory) 
    {
        return campaignReviews[_campaignId];
    }
    
    function getAverageRating(uint256 _campaignId) 
        external 
        view 
        campaignExists(_campaignId) 
        returns (uint256) 
    {
        CrowdfundingTypes.Review[] memory reviews = campaignReviews[_campaignId];
        if (reviews.length == 0) return 0;
        
        uint256 totalRating = 0;
        for (uint256 i = 0; i < reviews.length; i++) {
            totalRating += reviews[i].rating;
        }
        
        return totalRating / reviews.length;
    }
    
    // Rewards
    function addReward(uint256 _campaignId, uint256 _minAmount, string memory _description, uint256 _maxQuantity) 
        external 
        campaignExists(_campaignId) 
        onlyCampaignCreator(_campaignId) 
    {
        require(campaigns[_campaignId].status == CrowdfundingTypes.CampaignStatus.Active, "Campaign not active");
        require(_minAmount > 0, "Min amount must be > 0");
        require(campaignRewards[_campaignId].length < 5, "Max 5 rewards");
        
        campaignRewards[_campaignId].push(CrowdfundingTypes.Reward({
            minAmount: _minAmount,
            description: _description,
            maxQuantity: _maxQuantity,
            claimed: 0
        }));
        
        emit RewardAdded(_campaignId, campaignRewards[_campaignId].length - 1, _minAmount);
    }
    
    function getCampaignRewards(uint256 _campaignId) 
        external 
        view 
        campaignExists(_campaignId) 
        returns (CrowdfundingTypes.Reward[] memory) 
    {
        return campaignRewards[_campaignId];
    }
}