// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract FrenshArabicCoin is ERC20 {

    // Adresse de l’auteur du contrat
    address public author;

    // Meilleur joueur
    address public leader;
    uint256 public highScore;

    // Structure d'un score
    struct Score {
        uint256 points;
        uint256 date;
        string levelId; // Pour le BONUS
    }

    // Historique des scores par joueur
    mapping(address => Score[]) public scores;

    constructor() ERC20("Frensh Arabic Coin", "FAC") {
        author = msg.sender;
        _mint(msg.sender, 100 * 10 ** decimals()); // allocation initiale
    }

    /// @notice Mint public libre
    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }

    /// @notice Enregistre le score d’un joueur et distribue les récompenses
    function submitScore(uint256 _points, string memory _levelId) external {
        require(_points > 0, "Score invalide");

        // 1. Enregistrer le score
        scores[msg.sender].push(
            Score({points: _points, date: block.timestamp, levelId: _levelId})
        );

        // 2. Minter le score pour le joueur
        _mint(msg.sender, _points * 10 ** decimals());

        // 3. L’auteur recoit toujours 10 tokens
        _mint(author, 10 * 10 ** decimals());

        // 4. Vérifier si nouveau leader
        if (_points > highScore) {
            leader = msg.sender;
            highScore = _points;
        }

        // 5. Récompenser le leader actuel avec 5 tokens
        if (leader != address(0)) {
            _mint(leader, 5 * 10 ** decimals());
        }
    }

    /// @notice Récupère les derniers scores d’un joueur
    function getScores(address player)
        external
        view
        returns (Score[] memory)
    {
        return scores[player];
    }

}