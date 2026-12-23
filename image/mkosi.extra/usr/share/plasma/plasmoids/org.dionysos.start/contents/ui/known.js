.pragma library

// What people type when they come from Windows, and what to tell them.
// instead: another app does the same. use: the app that runs it. install: the same app. web: a site. closed: its maker refuses this system.
// Games: state on 2026-12-23 in areweanticheatyet.com, and Epic's announcement of 2026-12-02 for Fortnite.
const office = "org.libreoffice.LibreOffice";
const list = [
    { names: ["Aide", "Help", "Hilfe", "Ayuda", "Aiuto"], kind: "help", app: "DionysOS", entry: "org.dionysos.welcome" },
    { names: ["Word", "Microsoft Word"], kind: "instead", app: "LibreOffice Writer", id: office, entry: office + ".writer" },
    { names: ["Excel", "Microsoft Excel"], kind: "instead", app: "LibreOffice Calc", id: office, entry: office + ".calc" },
    { names: ["PowerPoint", "Microsoft PowerPoint"], kind: "instead", app: "LibreOffice Impress", id: office, entry: office + ".impress" },
    { names: ["Office", "Microsoft 365", "Microsoft Office", "Pack Office"], kind: "instead", app: "LibreOffice", id: office },
    { names: ["Outlook"], kind: "instead", app: "Thunderbird", id: "org.mozilla.Thunderbird" },
    { names: ["Photoshop", "Adobe Photoshop"], kind: "instead", app: "GIMP", id: "org.gimp.GIMP" },
    { names: ["Illustrator", "Adobe Illustrator"], kind: "instead", app: "Inkscape", id: "org.inkscape.Inkscape" },
    { names: ["Premiere Pro", "Adobe Premiere", "CapCut", "Clipchamp", "Movie Maker"], kind: "instead", app: "Kdenlive", id: "org.kde.kdenlive" },
    { names: ["Paint", "MS Paint", "Microsoft Paint"], kind: "instead", app: "KolourPaint", id: "org.kde.kolourpaint" },
    { names: ["Edge", "Microsoft Edge"], kind: "instead", app: "Vivaldi", id: "com.vivaldi.Vivaldi" },
    { names: ["Chrome", "Google Chrome"], kind: "install", id: "com.google.Chrome" },
    { names: ["Discord"], kind: "install", id: "com.discordapp.Discord" },
    { names: ["Minecraft"], kind: "install", id: "com.mojang.Minecraft" },
    { names: ["OBS Studio"], kind: "install", id: "com.obsproject.Studio" },
    { names: ["Signal"], kind: "install", id: "org.signal.Signal" },
    { names: ["Spotify"], kind: "install", id: "com.spotify.Client" },
    { names: ["Steam"], kind: "install", id: "com.valvesoftware.Steam" },
    { names: ["Telegram"], kind: "install", id: "org.telegram.desktop" },
    { names: ["VLC"], kind: "install", id: "org.videolan.VLC" },
    { names: ["Zoom"], kind: "install", id: "us.zoom.Zoom" },
    { names: ["Epic Games", "Epic Games Launcher", "GOG"], kind: "use", app: "Heroic", id: "com.heroicgameslauncher.hgl" },
    { names: ["Rocket League"], kind: "use", app: "Heroic", id: "com.heroicgameslauncher.hgl" },
    { names: ["Roblox"], kind: "use", app: "Sober", id: "org.vinegarhq.Sober" },
    { names: ["Bitwarden"], kind: "install", id: "com.bitwarden.desktop" },
    { names: ["ChatGPT"], kind: "web", url: "https://chatgpt.com" },
    { names: ["Gmail"], kind: "web", url: "https://mail.google.com" },
    { names: ["Google Drive"], kind: "web", url: "https://drive.google.com" },
    { names: ["YouTube Music"], kind: "web", url: "https://music.youtube.com" },
    { names: ["Deezer"], kind: "web", url: "https://www.deezer.com" },
    { names: ["Disney+", "Disney Plus"], kind: "web", url: "https://www.disneyplus.com" },
    { names: ["Instagram"], kind: "web", url: "https://www.instagram.com" },
    { names: ["Microsoft Teams", "Teams"], kind: "web", url: "https://teams.microsoft.com" },
    { names: ["Netflix"], kind: "web", url: "https://www.netflix.com" },
    { names: ["Prime Video", "Amazon Prime"], kind: "web", url: "https://www.primevideo.com" },
    { names: ["Snapchat"], kind: "web", url: "https://web.snapchat.com" },
    { names: ["TikTok"], kind: "web", url: "https://www.tiktok.com" },
    { names: ["Twitch"], kind: "web", url: "https://www.twitch.tv" },
    { names: ["WhatsApp"], kind: "web", url: "https://web.whatsapp.com" },
    { names: ["YouTube"], kind: "web", url: "https://www.youtube.com" },
    { names: ["Fortnite"], kind: "soon" },
    { names: ["Apex Legends"], kind: "closed" },
    { names: ["Battlefield 6"], kind: "closed" },
    { names: ["Call of Duty", "Warzone"], kind: "closed" },
    { names: ["Destiny 2"], kind: "closed" },
    { names: ["EA FC", "EA Sports FC", "FIFA"], kind: "closed" },
    { names: ["GTA Online"], kind: "closed" },
    { names: ["League of Legends", "LoL"], kind: "closed" },
    { names: ["Rainbow Six Siege", "R6"], kind: "closed" },
    { names: ["Rust"], kind: "closed" },
    { names: ["Valorant"], kind: "closed" },
];

function plain(text) {
    return text.toLowerCase().normalize("NFD").replace(/[^a-z0-9+]/g, "");
}

// The best answer to what is typed, or null. Two letters are enough only for a full name.
function answer(typed) {
    const text = plain(typed);
    let best = null;
    for (const known of list) {
        for (const name of known.names) {
            if (plain(name) === text) {
                return Object.assign({ name: name }, known);
            }
            if (!best && text.length > 2 && plain(name).startsWith(text)) {
                best = Object.assign({ name: name }, known);
            }
        }
    }
    return best;
}
