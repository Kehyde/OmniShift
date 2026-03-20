// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "openzeppelin-contracts/contracts/security/Pausable.sol";
import "openzeppelin-contracts/contracts/access/Ownable.sol";

contract BrideBrain is Pausable, Ownable {
    uint256  public immutable chainId;
    uint256 public nonce;

    mapping(bytes32 => bool) public processedMessages;

    event Locked(
        address indexed sender,
        address indexed token,
        uint256 amount,
        address recipient,
        uint256 destinationChainId,
        uint256 nonce
    );

    event Minted(
        address indexed recipient,
        address indexed token,
        uint256 amount,
        uint256 nonce
    );

    constructor(uint256 _chainId) {
        chainId = _chainId;
    }

    function lock(
        address token,
        address recipient,
        uint256 amount,
        uint256 destinationChainId
    ) external whenNotPaused {
        require(amount > 0, "Invalid amount");

        nonce++;

        //add the ERC-20 transfer here later

        emit Locked(
            msg.sender,
            token,
            amount,
            recipient,
            destinationChainId,
            nonce
        );
    }

    function mint(
        address token,
        uint256 amount,
        address recipient, 
        uint256 _nonce, 
        uint256 sourceChainId
        ) external whenNotPaused {
            bytes32 messageHash = keccak256(
                abi.encodePacked(
                    sourceChainId,
                    chainId,
                    token,
                    amount,
                    recipient,
                    _nonce
                )
            );

            require(!processedMessages[messageHash], "Already processed");

            processedMessages[messageHash] = true;

            // ERC-20 minting logic will go here

            emit Minted(recipient, token, amount, _nonce);
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause()
    }
}