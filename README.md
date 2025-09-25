# Whack-a-Mole Blockchain (Polygon Amoy)

Jeu Whack-a-Mole connecté à la blockchain (ERC-20) avec:

- Connexion MetaMask et affichage du compte
- Soumission on-chain du score via un contrat ERC-20
- Récompenses automatiques (joueur, auteur, leader)
- Classement basé sur les transactions on-chain (logs Transfer)

Fichiers clés:

- [play/index.html](play/index.html)
- [play/js/habibiScript.js](play/js/habibiScript.js)
- [server.js](server.js)
- [FrenshArabicCoin.sol](FrenshArabicCoin.sol)

Fonctions JavaScript importantes:

- [toolsBox.connectMetaMask()](play/js/habibiScript.js:583) — Connexion MetaMask, switch réseau Polygon Amoy, initialisation ethers/contrat, mise à jour UI
- [initWalletListeners()](play/js/habibiScript.js:1137) — Restaure l’état si autorisé, écoute accountsChanged et chainChanged
- [Get50BestResults()](play/js/habibiScript.js:1272) — Récupère les transferts ERC-20 via RPC Amoy, calcule/affiche le ladder
- Constante PORT par défaut — [const PORT = process.env.PORT || 3000;](server.js:9)

Adresse du contrat ERC-20:

- 0x374922178817AF404Abc5F8D61d91BeD1e7153fa (attendu sur Polygon Amoy)

Contrat (résumé logique)

- submitScore(points, levelId)
  - Enregistre le score pour msg.sender
  - Mint pour msg.sender: points \* 10^decimals
  - Mint pour l’auteur du contrat: 10 \* 10^decimals
  - Si nouveau meilleur score: met à jour leader/highScore
  - Mint pour le leader actuel: 5 \* 10^decimals

Voir l’implémentation dans [FrenshArabicCoin.sol](FrenshArabicCoin.sol).

Prérequis

- Node.js 18+ (testé avec Node 20)
- NPM
- Navigateur avec MetaMask installé
- Compte sur Polygon Amoy (testnet), avec un peu de POL (Amoy) pour payer le gas

Installation

1. Installer les dépendances:
   - npm install
2. Lancer le serveur local:
   - Windows (port libre auto): set PORT=3001 && node server.js
   - Par défaut sur 3000: node server.js
3. Ouvrir l’application:
   - http://localhost:3000 ou http://localhost:3001

Réseau Blockchain — Polygon Amoy

- Le dApp bascule automatiquement vers Polygon Amoy (chainId 80002 / 0x13882) via MetaMask.
- Paramètres ajoutés si nécessaire:
  - RPC: https://rpc-amoy.polygon.technology/
  - Explorer: https://amoy.polygonscan.com/
  - Devise: POL (18 décimales)

Intégration MetaMask

- Bouton “Connect MetaMask”:
  - Au clic, MetaMask s’ouvre et autorise le compte.
  - Le bouton devient “Connecté: 0x1234…” et l’UI affiche “Compte: 0x…”.
- Reconnexion automatique:
  - Si vous avez déjà autorisé le site, la connexion est restaurée au chargement (voir [initWalletListeners()](play/js/habibiScript.js:1137)).

Soumission du score on-chain

- À la fin de partie (bouton Submit score): le jeu appelle submitScore(points, "level1") sur le contrat.
- Le contrat distribue automatiquement:
  - Mint = points pour le joueur
  - +10 tokens pour l’auteur
  - +5 tokens pour le leader
- La transaction peut prendre quelques secondes à se finaliser.

Classement (High Scores)

- Onglet “High Scores” récupère les derniers transferts ERC-20 du token (événements Transfer) via le RPC Amoy.
- Affiche, pour chaque transaction:
  - Date locale
  - Montant du transfert (formaté avec les décimales du token)
  - Préfixe (6 premiers caractères) du hash de transaction
- Tri: par montant décroissant, top 50.
- Le code n’exige pas d’API key (lecture directe des logs via getLogs). Vous pouvez remplacer par PolygonScan si vous avez une clé (voir [Get50BestResults()](play/js/habibiScript.js:1272)).

Cheat Sheet des commandes

- Installer: npm install
- Lancer (port par défaut 3000): node server.js
- Lancer sur un autre port (ex: 3001, Windows): set PORT=3001 && node server.js

Dépannage

- EADDRINUSE: address already in use :3000
  - Un autre processus utilise le port 3000.
  - Solutions:
    - Tuer le processus (Windows): netstat -ano | findstr :3000 puis taskkill /PID <PID> /F
    - Ou démarrer sur un autre port: set PORT=3001 && node server.js
- ethers is not defined
  - Causé par un CDN ethers non accessible.
  - Le projet utilise désormais: https://unpkg.com/ethers@5.7.2/dist/ethers.umd.min.js dans [index.html](play/index.html)
- Le ladder n’affiche rien
  - Le contrat n’est peut-être pas déployé sur Polygon Amoy à l’adresse spécifiée.
  - Soumettez un score pour générer des transferts ERC-20, puis ré-ouvrez High Scores.
  - Vérifiez la console du navigateur pour d’éventuels logs/erreurs RPC.
- MetaMask ne se connecte pas
  - Assurez-vous que MetaMask est installé et déverrouillé.
  - Acceptez le switch vers Polygon Amoy quand demandé.

Sécurité (contrat)

- La fonction mint(address,uint256) est publique (non restreinte).
- Dans un contexte production, restreignez la frappe (onlyOwner, rôles, etc.) pour éviter une création arbitraire de tokens.
- Ici, c’est volontairement ouvert pour la démo/jeu.

Personnalisation

- Adresse du contrat: modifiez la constante CONTRACT_ADDRESS dans [habibiScript.js](play/js/habibiScript.js).
- Texte UI: modifiable dans [index.html](play/index.html).
- Règles de jeu: dans l’objet gameEngine de [habibiScript.js](play/js/habibiScript.js).

Licence

- MIT
- Voir [LICENSE](LICENSE)

Crédits

- Jeu fondé sur un projet open-source Whack-a-Mole adapté pour l’intégration blockchain.
