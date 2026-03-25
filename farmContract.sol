// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.27;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
// Token holders will be able to destroy their tokens
import {ERC721Burnable} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721Burnable.sol";
// Contracts can be paused for emergency situations
import {ERC721Pausable} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721Pausable.sol";
// Allow access to items stored via URI
import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";

contract MyToken is ERC721, ERC721URIStorage,ERC721Pausable, ERC721Burnable,Ownable {
    uint256 private _nextTokenId;

    constructor(address initialOwner)
        ERC721("MyToken", "MTK")
        // Access Control: Ownable.
        // A single account authorized for all privileged actions 
        Ownable(initialOwner)

    {}

    // Pause contracts
    function pause() public onlyOwner {
        _pause();
    }

    // Unpause contracts
    function unpause() public onlyOwner {
        _unpause();
    }
    // Mint Tokens without token Id auto-increment
    function safeMint(address to, string memory uri) 
        public 
        onlyOwner
        returns (uint256)
    {
        uint256 tokenId = _nextTokenId++;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
        return tokenId;
    }


    // Mint tokens with token Id auto-increment
    uint256 private _nextTokenId;

    function safeMint(address to) public onlyOwner returns (uint256) {
        uint256 tokenId = _nextTokenId++;
        _safeMint(to, tokenId);
        return tokenId;
    }

    //pausable
    function _update(address to, uint256 tokenId, address auth) 
        internal
        override(ERC721, ERC721Pausable)
        returns (address)
    {
        return super._update(to, tokenId, auth);
    }

    // token Uri storage
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }
   
    
}

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol"; // Access: Roles. Separate roles for each
// actions. A role can have many privileged accounts.

contract MyToken is ERC721, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    constructor(address defaultAdmin) ERC721("MyToken", "MTK") {
        _grantRole(DEFAULT_ADMIN_ROLE, defaultAdmin);
        _grantRole(MINTER_ROLE, minter);
    }
    
    // Mint Tokens
    function safeMint(address to, uint256 tokenId) public onlyRole(MINTER_ROLE) {
        _safeMint(to, tokenId);
    }

    

    
    // The following functions are overrides required by Solidity
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}

// Access: Managed.
// Enables a central contract to define a policy that allows
// certain callers to access certain functions. 
import {AccessManaged} from "@openzeppelin/contracts/access/manager/AccessManaged.sol";

contract MyToken is ERC721, AccessManaged {
    constructor(address initialAuthority) 
        ERC721("MyToken", "MTK")
        AccessManaged(initialAuthority)
    {}

    // Mint tokens
    function safeMint(address to, uint256 tokenId) public restricted {
        _safeMint(to, tokenId);
    }
}