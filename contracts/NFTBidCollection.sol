// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import '@openzeppelin/contracts/token/ERC721/ERC721.sol';
import '@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol';
import '@openzeppelin/contracts/access/Ownable.sol';

contract NFTBidCollection is ERC721, ERC721URIStorage, Ownable {
    uint256 private _nextTokenId;

    struct Auction {
        address seller;
        uint256 highestBid;
        address highestBidder;
        uint256 startTime;
        uint256 endTime;
        bool active;
        bool exists;
    }

    mapping(uint256 => Auction) public auctions;

    event Minted(address indexed to, uint256 tokenId, string tokenURI);
    event AuctionCreated(
        uint256 indexed tokenId,
        address indexed seller,
        uint256 startingPrice,
        uint256 startTime,
        uint256 endTime
    );
    event BidPlaced(
        uint256 indexed tokenId,
        address indexed bidder,
        uint256 amount
    );
    event AuctionEnded(uint256 indexed tokenId, address winner, uint256 amount);
    event AuctionCanceled(uint256 indexed tokenId);

    constructor() ERC721('NFTBid Collection', 'NBC') Ownable(msg.sender) {}

    function mintNFT(
        address to,
        string memory _tokenURI
    ) public onlyOwner returns (uint256) {
        uint256 tokenId = _nextTokenId++;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, _tokenURI);
        emit Minted(to, tokenId, _tokenURI);
        return tokenId;
    }

    function createAuction(
        uint256 tokenId,
        uint256 startingPrice,
        uint256 startTime,
        uint256 endTime
    ) external {
        require(ownerOf(tokenId) == msg.sender, 'Caller must own NFT');
        require(!auctions[tokenId].exists, 'Auction already exists');
        require(endTime > startTime, 'End time must be after start time');
        require(
            startTime >= block.timestamp,
            'Start time must be in the future'
        );

        // Escrow the NFT
        transferFrom(msg.sender, address(this), tokenId);

        auctions[tokenId] = Auction({
            seller: msg.sender,
            highestBid: startingPrice,
            highestBidder: address(0),
            startTime: startTime,
            endTime: endTime,
            active: true,
            exists: true
        });

        emit AuctionCreated(
            tokenId,
            msg.sender,
            startingPrice,
            startTime,
            endTime
        );
    }

    function placeBid(uint256 tokenId) external payable {
        Auction storage auction = auctions[tokenId];
        require(auction.active, 'Auction not active');
        require(block.timestamp >= auction.startTime, 'Auction not started');
        require(block.timestamp <= auction.endTime, 'Auction ended');
        require(msg.value > auction.highestBid, 'Bid too low');
        require(msg.sender != auction.seller, 'Seller cannot bid');

        address previousHighestBidder = auction.highestBidder;
        uint256 previousHighestBid = auction.highestBid;

        auction.highestBid = msg.value;
        auction.highestBidder = msg.sender;

        if (previousHighestBidder != address(0)) {
            payable(previousHighestBidder).transfer(previousHighestBid);
        }

        emit BidPlaced(tokenId, msg.sender, msg.value);
    }

    function endAuction(uint256 tokenId) external {
        Auction storage auction = auctions[tokenId];
        require(auction.exists, 'Auction does not exist');
        require(auction.active, 'Auction already ended');
        require(block.timestamp > auction.endTime, 'Auction still ongoing');

        auction.active = false;

        if (auction.highestBidder != address(0)) {
            // Transfer NFT to winner
            _transfer(address(this), auction.highestBidder, tokenId);
            // Transfer ETH to seller
            payable(auction.seller).transfer(auction.highestBid);
            emit AuctionEnded(
                tokenId,
                auction.highestBidder,
                auction.highestBid
            );
        } else {
            // No bids, return NFT to seller
            _transfer(address(this), auction.seller, tokenId);
            emit AuctionEnded(tokenId, address(0), 0);
        }
    }

    function cancelAuction(uint256 tokenId) external {
        Auction storage auction = auctions[tokenId];
        require(auction.active, 'Auction not active');
        require(msg.sender == auction.seller, 'Only seller can cancel');
        require(auction.highestBidder == address(0), 'Cannot cancel with bids');

        auction.active = false;
        _transfer(address(this), auction.seller, tokenId);

        emit AuctionCanceled(tokenId);
    }

    function getAuction(
        uint256 tokenId
    )
        external
        view
        returns (
            address seller,
            uint256 highestBid,
            address highestBidder,
            uint256 endTime,
            bool active
        )
    {
        Auction storage auction = auctions[tokenId];
        return (
            auction.seller,
            auction.highestBid,
            auction.highestBidder,
            auction.endTime,
            auction.active
        );
    }

    // The following functions are overrides required by Solidity.

    function tokenURI(
        uint256 tokenId
    ) public view override(ERC721, ERC721URIStorage) returns (string memory) {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC721, ERC721URIStorage) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
