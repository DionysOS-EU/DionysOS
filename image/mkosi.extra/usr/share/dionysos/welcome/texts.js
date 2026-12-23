.pragma library

const fr = {
    title: "Bienvenue",
    back: "Retour", next: "Continuer", finish: "Terminer",
    steps: [
        { title: "Bienvenue", text: "Sans compte, sans publicité, sans pistage." },
        { title: "Internet", online: "Connecté", offline: "Pas encore connecté", action: "Choisir un réseau" },
        { title: "Raccourcis",
          keys: [["Win", "Menu et recherche"], ["Win + E", "Fichiers"], ["Win + V", "Presse-papiers"],
                 ["Win + Maj + S", "Capture d'écran"], ["Win + L", "Verrouiller"],
                 ["Ctrl + Maj + Échap", "Fermer une application bloquée"]] },
        { title: "Applications", text: "Les autres sont dans le Magasin.",
          install: "Installer", offline: "Pas de connexion", background: "Vous pouvez continuer pendant l'installation." },
        { title: "En cas de problème",
          text: "Mise à jour ratée : la version précédente revient toute seule.\n\nAutre souci après une mise à jour : ouvrez « Réparation » dans le menu Démarrer.\n\nFichier supprimé : il est dans la Corbeille.\n\nDisque cassé : gardez une copie de vos fichiers ailleurs." },
        { title: "C'est prêt", text: "Pour revoir ces pages : « Bienvenue » dans le menu Démarrer." },
    ],
};

const en = {
    title: "Welcome",
    back: "Back", next: "Continue", finish: "Finish",
    steps: [
        { title: "Welcome", text: "No account, no ads, no tracking." },
        { title: "Internet", online: "Connected", offline: "Not connected yet", action: "Choose a network" },
        { title: "Shortcuts",
          keys: [["Win", "Menu and search"], ["Win + E", "Files"], ["Win + V", "Clipboard"],
                 ["Win + Shift + S", "Screenshot"], ["Win + L", "Lock"],
                 ["Ctrl + Shift + Esc", "Close a frozen app"]] },
        { title: "Apps", text: "Find the others in the Store.",
          install: "Install", offline: "No connection", background: "You can continue during the installation." },
        { title: "If something goes wrong",
          text: "Failed update: the previous version comes back by itself.\n\nOther trouble after an update: open “Repair” in the Start menu.\n\nDeleted file: it is in the Trash.\n\nBroken disk: keep a copy of your files elsewhere." },
        { title: "Ready", text: "To see these pages again: “Welcome” in the Start menu." },
    ],
};

function forLanguage(name) {
    return name.startsWith("fr") ? fr : en;
}
