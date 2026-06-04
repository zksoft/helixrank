// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// HelixRank — USDC leaderboard with seasons
contract HelixRank {
    address public owner;
    uint256 public season;
    uint256 public entryFee = 0.01 ether;
    struct Entry { address player; uint256 score; uint256 stake; }
    Entry[] public leaderboard;
    mapping(address => uint256) public playerIdx;
    mapping(address => bool)    public onBoard;
    event Submitted(address indexed player, uint256 score, uint256 season);
    event SeasonReset(uint256 newSeason);
    constructor() { owner = msg.sender; }
    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    function submit(uint256 score) external payable {
        require(msg.value >= entryFee, "Entry fee required");
        if (!onBoard[msg.sender]) {
            playerIdx[msg.sender] = leaderboard.length;
            leaderboard.push(Entry(msg.sender, score, msg.value));
            onBoard[msg.sender] = true;
        } else {
            Entry storage e = leaderboard[playerIdx[msg.sender]];
            if (score > e.score) e.score = score;
            e.stake += msg.value;
        }
        emit Submitted(msg.sender, score, season);
    }
    function getTop(uint256 n) external view returns (address[] memory players, uint256[] memory scores) {
        uint256 len = leaderboard.length < n ? leaderboard.length : n;
        players = new address[](len);
        scores  = new uint256[](len);
        Entry[] memory s = leaderboard;
        for (uint256 i = 0; i < s.length; i++)
            for (uint256 j = i+1; j < s.length; j++)
                if (s[j].score > s[i].score) { Entry memory tmp = s[i]; s[i] = s[j]; s[j] = tmp; }
        for (uint256 i = 0; i < len; i++) { players[i] = s[i].player; scores[i] = s[i].score; }
    }
    function resetSeason() external onlyOwner { delete leaderboard; season++; emit SeasonReset(season); }
    function boardSize() external view returns (uint256) { return leaderboard.length; }
    function setFee(uint256 fee) external onlyOwner { entryFee = fee; }
}