<p align="center">
  <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/logo/dionysos.png" width="112" alt="Logo de DionysOS : une grappe de six raisins, cinq bleus et un orange">
</p>

<h1 align="center">DionysOS</h1>

<p align="center"><strong>Vos habitudes de Windows, sur un système européen et libre qui se répare seul.</strong></p>

<p align="center"><a href="../../README.md">English</a> · Français</p>

<p align="center">
  <img src="../media/desktop-fr.webp" width="820" alt="Le bureau de DionysOS, menu Démarrer ouvert, en mode clair, puis en mode sombre : des vignes bleues au-dessus de la mer et un soleil orange.">
</p>

DionysOS est un système complet pour PC : menu Démarrer, barre des tâches, Magasin, et les applications que vous choisissez à l'installation. Aucun compte à créer, aucune publicité, aucune donnée envoyée chez nous, rien à payer. Il est basé sur Debian.

<!-- europe:start -->
**Européen à 51 %, tout compris** : 95 % des applications que vous voyez, 29 % des services en ligne, 29 % des fondations. [Comment nous comptons](../EUROPE.md)
<!-- europe:end -->

> [!IMPORTANT]
> **Pas encore prêt pour votre PC.** La version 72 s'installe, se met à jour et se répare seule dans une machine virtuelle. Elle n'a jamais tourné sur un vrai PC, et il n'y a rien à télécharger. Voir [ce qui est fait, qui l'a vérifié et ce qui reste](../STATUS.md) (en anglais).

## Une mauvaise mise à jour s'annule seule

Le disque contient deux systèmes complets. La mise à jour s'écrit sur celui que vous n'utilisez pas, pendant que vous travaillez. Si le nouveau système ne démarre pas, le PC revient seul à l'autre. Vos fichiers, vos applications et vos réglages sont rangés à part et ne changent pas.

Nous avons cassé une version exprès pour le vérifier. Le PC est revenu environ trois minutes et demie après le redémarrage, sans que personne n'y touche.

## Vous savez déjà vous en servir

Le menu Démarrer, la barre des tâches, les boutons des fenêtres et les raccourcis comme `Win+E` sont à leur place. Tapez « Word », il répond LibreOffice. Tapez « virus », il ouvre Sécurité. Aucun message ne vous demande de taper une commande.

L'installateur demande quelles applications vous voulez, Gmail et Steam compris. Quand un bon équivalent européen existe, il est sur la même ligne. Un clic cache cette colonne.

<p align="center">
  <img src="../media/installer-fr.webp" width="640" alt="L'installateur, page Vos applications : les applications connues avec leur pays à gauche, et un équivalent européen pour la plupart à droite">
</p>

## Difficile à pirater

- **Le système est en lecture seule.** Les applications que vous utilisez ne peuvent pas le modifier.
- **Les mises à jour sont signées.** Nous avons changé un octet dans un fichier, et le PC l'a refusé.
- **Le pare-feu refuse les connexions venues de l'extérieur.** Seule la recherche d'imprimantes et de téléviseurs obtient une réponse.
- **Les applications du Magasin sont isolées** du système.

Le démarrage sécurisé, le chiffrement du disque et la vérification du système à chaque lecture manquent encore. La fenêtre Sécurité le dit aussi :

<p align="center">
  <img src="../media/security-fr.webp" width="640" alt="La fenêtre Sécurité : système verrouillé, aucune porte ouverte, disque non chiffré, démarrage non vérifié, et les applications qui utilisent Internet">
</p>

## À votre goût

Clair ou sombre, votre photo, des couleurs tirées de l'image ou fixes. Les thèmes couvrent 32 pays européens, chacun avec son image et ses couleurs.

<p align="center">
  <img src="../media/appearance-fr.webp" width="640" alt="La fenêtre Apparence : clair ou sombre, couleur, touche peinte, taille, et les thèmes avec leur pays">
</p>

## Européen, et à personne

Nous prenons l'application ou le service européen quand il en existe un bon, et nous [listons chaque pièce](../EUROPE.md), les autres comprises (en anglais).

DionysOS ne dépend pas d'une entreprise ni d'un pays. Le code est ouvert sous EUPL, la licence publique de l'Union européenne. La base, [Debian](https://www.debian.org), est faite depuis 1993 par des bénévoles du monde entier. N'importe qui peut fabriquer DionysOS, le signer avec sa propre clé et continuer sans nous.

Un point faible reste : les corrections de sécurité arrivent sur un PC par les versions que ce projet fabrique. Un PC qui refabrique son système à partir des paquets de Debian est une idée de la [feuille de route](../ROADMAP.md), pas une fonction.

## Les outils

| | Nom | À quoi il sert | État |
| --- | --- | --- | --- |
| <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/icons/agora.png" width="36" alt=""> | **Magasin** · Agora | Trouver et installer des applications | KDE Discover, adapté |
| <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/icons/athena.png" width="36" alt=""> | **Sécurité** · [Athéna](https://github.com/DionysOS-EU/athena) | Montrer si le PC est protégé, et quelles applications vont sur Internet | Première version |
| <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/icons/ariadne.png" width="36" alt=""> | **Réparation** · Ariane | Revenir à la version précédente du système | Première version |
| <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/icons/pythia.png" width="36" alt=""> | **Assistant** · [Pythie](https://github.com/DionysOS-EU/pythia) | Répondre aux questions, sur votre PC ou chez Mistral en France. Éteint tant que vous ne demandez rien | Première version |
| <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/icons/argo.png" width="36" alt=""> | **[Argo](https://github.com/DionysOS-EU/argo)**, pour Windows | Dire ce qui marchera avant de changer | Première version |

## Ce qui ne marchera pas

Certains jeux en ligne refusent tout autre système que Windows, à cause de leur logiciel anti-triche. Certains logiciels professionnels, comme les Adobe récents, ne fonctionnent pas. Les micrologiciels des puces Wi-Fi et graphiques arrivent fermés de chez leurs fabricants, comme sur tous les systèmes.

## L'essayer dans une machine virtuelle

Pour les développeurs, sous Linux avec KVM, QEMU, Podman et Python. Les commandes sont dans le [README anglais](../../README.md#try-it-in-a-virtual-machine).

## Participer

[État du projet](../STATUS.md) · [Feuille de route](../ROADMAP.md) · [Architecture](../ARCHITECTURE.md) · [Tests](../TESTS.md) · [Contribuer](../../CONTRIBUTING.md) · [Signaler un problème de sécurité](../../SECURITY.md) · [Logo, icônes et images](https://github.com/DionysOS-EU/branding) (en anglais)

## Fait avec l'IA, au grand jour

Des agents d'IA écrivent une grande partie du code, des textes et des dessins, selon des [règles écrites](../../AGENTS.md). Un responsable décide et répond du résultat. La consommation et son prix sont dans le [README anglais](../../README.md#made-with-ai-in-the-open).

## Licence

Code : [EUPL-1.2](../../LICENSE). Le nom et le logo suivent la [politique de marque](../../TRADEMARK.md). DionysOS est un projet indépendant, sans lien avec Debian, KDE ou l'Union européenne.
