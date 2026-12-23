.pragma library

const fr = {
    title: "Installer DionysOS", back: "Retour", next: "Continuer", install: "Installer", restart: "Redémarrer",
    language: "Langue et clavier", languageText: "Ces choix restent modifiables plus tard.",
    languageLabel: "Langue", keyboardLabel: "Clavier", keyboardTest: "Essayez votre clavier ici",
    network: "Internet", online: "C'est fait, vous êtes connecté. Le réseau sera gardé après l'installation.",
    offline: "Vous pouvez installer sans Internet, et vous connecter plus tard.", networkAction: "Choisir un réseau",
    account: "Votre compte", accountText: "Il reste sur ce PC. Aucune adresse mail n'est demandée.",
    name: "Votre prénom", password: "Mot de passe", again: "Le même mot de passe",
    mismatch: "Les deux mots de passe sont différents.",
    keep: "Notez-le : personne ne peut le retrouver à votre place.",
    look: "Votre bureau",
    apps: "Vos applications", appsText: "Cochez, elles s'installeront à votre première connexion.",
    disk: "Où l'installer ?", reading: "Lecture des disques…", none: "Aucun disque assez grand (32 Go au moins).",
    unnamedDisk: "Disque sans nom", besideWindows: "À côté de Windows",
    beside: "À côté de ce qui existe", besideText: "Rien n'est effacé. Vous choisissez au démarrage.",
    whole: "Sur tout le disque", wholeText: "Tout ce que contient ce disque est effacé.",
    shrink: "Pour garder Windows, il faut d'abord lui prendre de la place. Dans Windows, ouvrez « Gestion des disques », clic droit sur C:, « Réduire le volume », au moins 40 000 Mo. Puis revenez ici.",
    confirm: "Dernière vérification", confirmBeside: "DionysOS s'ajoute dans l'espace libre de ce disque. Le reste n'est pas touché.",
    confirmWhole: "Tout le contenu de ce disque va disparaître, pour toujours :",
    confirmEmpty: "DionysOS va s'installer sur ce disque vide :",
    understood: "J'ai compris, ce disque sera effacé",
    unencrypted: "Vos fichiers ne sont pas chiffrés : quelqu'un qui vole ce PC peut les lire.",
    progress: { copy: "Copie du système…", start: "Préparation du démarrage…", account: "Création de votre compte…" },
    working: "Installation", workingText: "Quelques minutes. N'éteignez pas le PC.",
    done: "C'est prêt", doneText: "DionysOS est installé. Retirez la clé USB quand l'écran devient noir.",
    failed: "L'installation s'est arrêtée",
    failedText: "Le nouveau système n'est pas utilisable. Vous pouvez redémarrer et recommencer.", empty: "vide", detail: "À transmettre si vous demandez de l'aide : ",
};

const en = {
    title: "Install DionysOS", back: "Back", next: "Continue", install: "Install", restart: "Restart",
    language: "Language and keyboard", languageText: "You can change these later.",
    languageLabel: "Language", keyboardLabel: "Keyboard", keyboardTest: "Try your keyboard here",
    network: "Internet", online: "Done, you are connected. The network will be kept after the installation.",
    offline: "You can install without the Internet and connect later.", networkAction: "Choose a network",
    account: "Your account", accountText: "It stays on this PC. No mail address is needed.",
    name: "Your first name", password: "Password", again: "The same password",
    mismatch: "The two passwords are different.",
    keep: "Write it down: nobody can recover it for you.",
    look: "Your desktop",
    apps: "Your apps", appsText: "Tick them, and they install at your first login.",
    disk: "Where to install?", reading: "Reading the disks…", none: "No disk is large enough (at least 32 GB).",
    unnamedDisk: "Unnamed disk", besideWindows: "Next to Windows",
    beside: "Next to what is there", besideText: "Nothing is erased. You choose when the PC starts.",
    whole: "On the whole disk", wholeText: "Everything on this disk is erased.",
    shrink: "To keep Windows, first take some room from it. In Windows, open “Disk Management”, right-click C:, “Shrink Volume”, at least 40,000 MB. Then come back here.",
    confirm: "One last check", confirmBeside: "DionysOS is added in the free space of this disk. The rest is not touched.",
    confirmWhole: "Everything on this disk will disappear for good:",
    confirmEmpty: "DionysOS will be installed on this empty disk:",
    understood: "I understand, this disk will be erased",
    unencrypted: "Your files are not encrypted: someone who steals this PC can read them.",
    progress: { copy: "Copying the system…", start: "Preparing the start…", account: "Creating your account…" },
    working: "Installation", workingText: "A few minutes. Do not turn the PC off.",
    done: "Ready", doneText: "DionysOS is installed. Remove the USB stick when the screen turns black.",
    failed: "The installation stopped",
    failedText: "The new system cannot be used. You can restart and try again.", empty: "empty", detail: "To pass on if you ask for help: ",
};

// Name, locale, keyboard, time zone.
const languages = [
    ["Български", "bg_BG", "bg", "Europe/Sofia"], ["Čeština", "cs_CZ", "cz", "Europe/Prague"],
    ["Dansk", "da_DK", "dk", "Europe/Copenhagen"], ["Deutsch", "de_DE", "de", "Europe/Berlin"],
    ["Deutsch (Österreich)", "de_AT", "at", "Europe/Vienna"], ["Eesti", "et_EE", "ee", "Europe/Tallinn"],
    ["Ελληνικά", "el_GR", "gr", "Europe/Athens"], ["English (Ireland)", "en_IE", "ie", "Europe/Dublin"],
    ["English (UK)", "en_GB", "gb", "Europe/London"], ["Español", "es_ES", "es", "Europe/Madrid"],
    ["Français", "fr_FR", "fr", "Europe/Paris"], ["Français (Belgique)", "fr_BE", "be", "Europe/Brussels"],
    ["Gaeilge", "ga_IE", "ie", "Europe/Dublin"], ["Hrvatski", "hr_HR", "hr", "Europe/Zagreb"],
    ["Italiano", "it_IT", "it", "Europe/Rome"], ["Latviešu", "lv_LV", "lv", "Europe/Riga"],
    ["Lietuvių", "lt_LT", "lt", "Europe/Vilnius"], ["Magyar", "hu_HU", "hu", "Europe/Budapest"],
    ["Malti", "mt_MT", "mt", "Europe/Malta"], ["Nederlands", "nl_NL", "us", "Europe/Amsterdam"],
    ["Nederlands (België)", "nl_BE", "be", "Europe/Brussels"], ["Polski", "pl_PL", "pl", "Europe/Warsaw"],
    ["Português", "pt_PT", "pt", "Europe/Lisbon"], ["Română", "ro_RO", "ro", "Europe/Bucharest"],
    ["Slovenčina", "sk_SK", "sk", "Europe/Bratislava"], ["Slovenščina", "sl_SI", "si", "Europe/Ljubljana"],
    ["Suomi", "fi_FI", "fi", "Europe/Helsinki"], ["Svenska", "sv_SE", "se", "Europe/Stockholm"],
];
// One per layout, shown under the name of its country.
const keyboards = languages.filter((language, index) => languages.findIndex(other => other[2] === language[2]) === index)
    .map(language => ({ layout: language[2], locale: language[1] }));

// "Zoé B." gives "zoe-b", the account's technical name.
function accountName(name) {
    const plain = name.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase()
        .replace(/[^a-z0-9]+/g, "-").replace(/^[-0-9]+|-+$/g, "").slice(0, 30);
    return plain || "home";
}
