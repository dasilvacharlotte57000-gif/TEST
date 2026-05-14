# PvP Ranked FiveM - Template Copilot

Ce dépôt contient une base complète et patchée pour un mode `Ranked` (1v1, 2v2...) sur FiveM, prête à être utilisée et modifiée.

- Tous les handlers sont protégés contre les bugs de double ajout/évent, timer safe côté client.
- Exploite ESX, MySQL (si besoin), et propose une structure claire.

## Structure

- `fxmanifest.lua` – manifest de la ressource FiveM
- `config.lua` – configuration des maps, equipements, etc
- `client/ranked.lua` – logique client du mode ranked (prête & safe)
- `server/server.lua` – logique serveur, matchmaking, protection anti-doublon
- `support_copilot_chat.md` – toute l’aide/débogage Copilot
- *(option)* : SQL ou README supplémentaires

## Installation

1. Placer tous les fichiers dans un dossier du serveur.
2. Ajouter le dossier dans le `server.cfg`.
3. Vérifier la config (armes, maps, comptes ESX).
4. Si besoin : importer le SQL.

## Support

Historique de debug détaillé dans `support_copilot_chat.md`.

---

*Copilot ready !*
