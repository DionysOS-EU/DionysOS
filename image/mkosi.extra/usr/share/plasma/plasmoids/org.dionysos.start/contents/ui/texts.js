.pragma library

const fr = {
    start: "Démarrer", search: "Rechercher", searchAll: "Rechercher des applications, des réglages et des documents",
    pinned: "Épinglé", all: "Toutes les applications", back: "Retour", recent: "Récent",
    noRecent: "Vos derniers fichiers apparaîtront ici.", nothing: "Aucun résultat",
    pin: "Épingler", unpin: "Désépingler", pinBar: "Épingler à la barre des tâches", uninstall: "Désinstaller", account: "Compte", power: "Éteindre ou se déconnecter", lock: "Verrouiller",
    known: { european: "Équivalent européen de %1", stop: "Ne plus proposer d'équivalent européen", help: "Raccourcis, applications, en cas de problème", instead: "À la place de %1", use: "Pour %1", install: "À installer depuis le Magasin", web: "S'ouvre dans le navigateur",
             soon: "Pas encore jouable ici", closed: "Ne marche pas ici : son éditeur refuse ce système" },
};
const en = {
    start: "Start", search: "Search", searchAll: "Search for apps, settings, and documents",
    pinned: "Pinned", all: "All apps", back: "Back", recent: "Recent",
    noRecent: "Your latest files will appear here.", nothing: "No results",
    pin: "Pin", unpin: "Unpin", pinBar: "Pin to the taskbar", uninstall: "Uninstall", account: "Account", power: "Power off or sign out", lock: "Lock",
    known: { european: "European equivalent of %1", stop: "Stop offering European equivalents", help: "Shortcuts, apps, when something goes wrong", instead: "Instead of %1", use: "For %1", install: "Install it from the Store", web: "Opens in the browser",
             soon: "Not playable here yet", closed: "Does not work here: its maker refuses this system" },
};

function forLanguage(name) {
    return name.startsWith("fr") ? fr : en;
}
