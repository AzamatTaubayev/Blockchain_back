// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

library CrowdfundingTypes {
    
    enum CampaignStatus { Active, Successful, Failed, Completed }
    enum Category { Art, Technology, Education, Charity, Gaming, Ecology }
    
    struct Campaign {
        uint256 id;
        address payable creator;
        string title;
        string description;
        string imageHash;
        Category category;
        uint256 goalAmount;
        uint256 currentAmount;
        uint256 deadline;
        uint256 minDonation;
        CampaignStatus status;
        uint256 createdAt;
        bool fundsWithdrawn;
        uint256 totalDonors;
    }
    
    struct Milestone {
        string title;
        string description;
        uint256 percentage;
        uint256 targetDate;
        bool completed;
        bool approved;
        uint256 votesFor;
        uint256 votesAgainst;
    }
    
    struct Donation {
        address donor;
        uint256 amount;
        uint256 timestamp;
    }
    
    struct Review {
        address reviewer;
        uint256 rating;
        string comment;
        uint256 timestamp;
    }
    
    struct Reward {
        uint256 minAmount;
        string description;
        uint256 maxQuantity;
        uint256 claimed;
    }
}