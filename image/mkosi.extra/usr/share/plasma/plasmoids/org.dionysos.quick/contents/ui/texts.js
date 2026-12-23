.pragma library

const fr = {
    title: "Réglages rapides", saver: "Économie de batterie", night: "Lumière douce", dark: "Mode sombre", plane: "Mode avion",
    brightness: "Luminosité", volume: "Volume", output: "Sortie du son", back: "Retour", connected: "Connecté", connecting: "Connexion…",
    connect: "Se connecter", disconnect: "Se déconnecter", password: "Mot de passe", searching: "Recherche…", noDevice: "Aucun appareil", add: "Ajouter un appareil",
    more: "Plus de réglages", settings: "Réglages", left: "encore %1", full: "pleine dans %1",
};
const en = {
    title: "Quick settings", saver: "Battery saver", night: "Night light", dark: "Dark mode", plane: "Airplane mode",
    brightness: "Brightness", volume: "Volume", output: "Sound output", back: "Back", connected: "Connected", connecting: "Connecting…",
    connect: "Connect", disconnect: "Disconnect", password: "Password", searching: "Searching…", noDevice: "No device", add: "Add a device",
    more: "More settings", settings: "Settings", left: "%1 left", full: "full in %1",
};

function forLanguage(name) {
    return name.startsWith("fr") ? fr : en;
}
