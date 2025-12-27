// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./CrowdfundingTypes.sol";

contract CrowdfundingStorage {
    using CrowdfundingTypes for *;
    
    // State variables
    uint256 public campaignCounter;
    uint256 public totalCampaigns;
    uint256 public successfulCampaigns;
    uint256 public totalRaised;
    
    // Mappings
    mapping(uint256 => CrowdfundingTypes.Campaign) public campaigns;
    mapping(uint256 => CrowdfundingTypes.Milestone[]) public campaignMilestones;
    mapping(uint256 => CrowdfundingTypes.Donation[]) public campaignDonations;
    mapping(uint256 => mapping(address => uint256)) public donorContributions;
    mapping(uint256 => CrowdfundingTypes.Review[]) public campaignReviews;
    mapping(uint256 => CrowdfundingTypes.Reward[]) public campaignRewards;
    mapping(uint256 => mapping(uint256 => mapping(address => bool))) public milestoneVotes;
    mapping(uint256 => mapping(address => bool)) public hasReviewed;
    
    // Events
    event CampaignCreated(uint256 indexed campaignId, address indexed creator, string title, uint256 goalAmount, uint256 deadline);
    event DonationReceived(uint256 indexed campaignId, address indexed donor, uint256 amount);
    event CampaignStatusUpdated(uint256 indexed campaignId, CrowdfundingTypes.CampaignStatus status);
    event FundsWithdrawn(uint256 indexed campaignId, address indexed creator, uint256 amount);
    event RefundIssued(uint256 indexed campaignId, address indexed donor, uint256 amount);
    event MilestoneAdded(uint256 indexed campaignId, uint256 milestoneIndex, string title);
    event MilestoneVoted(uint256 indexed campaignId, uint256 milestoneIndex, address indexed voter, bool approved);
    event MilestoneApproved(uint256 indexed campaignId, uint256 milestoneIndex);
    event ReviewAdded(uint256 indexed campaignId, address indexed reviewer, uint256 rating);
    event RewardAdded(uint256 indexed campaignId, uint256 rewardIndex, uint256 minAmount);
    event RewardClaimed(uint256 indexed campaignId, uint256 rewardIndex, address indexed donor);
    
    // Modifiers
    modifier campaignExists(uint256 _campaignId) {
        require(_campaignId < campaignCounter, "Campaign does not exist");
        _;
    }
    
    modifier onlyCampaignCreator(uint256 _campaignId) {
        require(campaigns[_campaignId].creator == msg.sender, "Not campaign creator");
        _;
    }
    
    modifier campaignActive(uint256 _campaignId) {
        require(campaigns[_campaignId].status == CrowdfundingTypes.CampaignStatus.Active, "Campaign not active");
        require(block.timestamp < campaigns[_campaignId].deadline, "Campaign deadline passed");
        _;
    }
    
    modifier campaignEnded(uint256 _campaignId) {
        require(block.timestamp >= campaigns[_campaignId].deadline, "Campaign still active");
        _;
    }
    
    modifier hasDonated(uint256 _campaignId) {
        require(donorContributions[_campaignId][msg.sender] > 0, "You haven't donated");
        _;
    }
}