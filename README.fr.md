# Asterhall Circuits

[English](README.md) | **Français**

Des blocs logiques compacts, des capteurs, un bouton à minuterie et un générateur infini pour tes bases de No Man's Sky. Ils se branchent comme les interrupteurs du jeu.

![Les blocs](docs/blocks.webp)

## Les blocs

Ils se trouvent avec les pièces électriques du menu de construction, dans la langue de ton jeu.

| Bloc | Son effet |
| --- | --- |
| Bloc ET (2, 3 ou 4 entrées) | Le courant passe seulement si toutes les commandes sont alimentées. |
| Bloc NON-OU (2 ou 4 entrées) | Le courant passe seulement si aucune commande n'est alimentée. |
| Bloc A SANS B | Le courant passe seulement si A est alimentée et que B ne l'est pas. |
| Capteur de présence | Le courant passe quand un joueur à pied est à moins de 15 mètres. |
| Capteur de porte automatique | Coupe le courant, donc ouvre la porte, quand un joueur à pied est à moins de 3 mètres. |
| Capteur de jour | Fournit un faible courant le jour. À brancher sur une commande. |
| Capteur de tempête | Le courant passe pendant les tempêtes. |
| Clignotant | Une seconde allumé, une seconde éteint. |
| Bouton à minuterie | Une pression laisse passer le courant 30 secondes. |
| Générateur infini | Alimente toute la base, sans carburant ni soleil. |

**Garde le mod tant que tes bases utilisent ses blocs.** Sans lui, ils peuvent disparaître.

## Installation

**[Télécharger la dernière version](https://github.com/asterhall-nms/asterhall-circuits/releases/latest)**, puis choisis **une seule** méthode :

- **Avec Vortex :** glisse `Asterhall-Circuits.zip` dans la page des mods, puis installe, active et déploie.
- **À la main :** ouvre le zip et copie le dossier `Asterhall Circuits` dans `No Man's Sky\GAMEDATA\MODS`. Crée le dossier `MODS` s'il n'existe pas.

Ferme d'abord le jeu, et garde une copie de ta sauvegarde.

## Le charger en premier

Si tu utilises aussi un mod qui ajoute beaucoup de pièces de construction, le jeu peut manquer de place pour les prises : les blocs apparaissent alors sans prises. Charger Asterhall Circuits en premier règle ce problème. Choisis une seule façon :

- **Avec [Startuner](https://github.com/clement669/nms-mod-config-menu)** (gratuit, facultatif) : installe le mod, lance le jeu une fois jusqu'au menu, ferme-le, puis ouvre Startuner. Il place le mod en premier tout seul, et permet de régler les portées et les délais.
- **Avec `Asterhall-Circuits-Load-first.zip`**, sur la même page de téléchargement : décompresse-le, ferme le jeu et double-clique sur le fichier .bat. Il fait une copie de sauvegarde et peut annuler son changement.

Si tu n'utilises que de petits mods, tu n'as sans doute rien à faire.

## Bon à savoir

- Confirmé en jeu : les blocs ET et NON-OU, leurs prises, et le Capteur de porte automatique. Pas encore entièrement confirmé : les autres blocs, les réglages, les noms traduits et le multijoueur.
- Une mise à jour du jeu peut demander une nouvelle version du mod.
- À côté d'un très gros mod de construction, quelques pièces de cet autre mod peuvent perdre leurs points d'accroche.
- Les traductions n'ont pas été relues par des personnes dont c'est la langue, sauf le français. Les corrections sont bienvenues dans la page Issues.

## Vérifier ton téléchargement (facultatif)

Chaque version porte une attestation GitHub : la preuve que le fichier a été fabriqué par GitHub à partir de cette page, et qu'il n'a pas changé depuis. Elle dit d'où vient le fichier, pas qu'il est sans défaut. Avec [GitHub CLI](https://cli.github.com) installé :

```
gh attestation verify Asterhall-Circuits.zip --repo asterhall-nms/asterhall-circuits
```

## Licence

Par Clément Gagnot. Utilisation, modification et partage libres pour tout usage non commercial, sous licence [PolyForm Noncommercial 1.0.0](LICENSE.md). Beaucoup de fichiers sont adaptés du jeu : ces modèles et ces données appartiennent à Hello Games. No Man's Sky appartient à Hello Games, qui n'est pas affilié à ce mod.
