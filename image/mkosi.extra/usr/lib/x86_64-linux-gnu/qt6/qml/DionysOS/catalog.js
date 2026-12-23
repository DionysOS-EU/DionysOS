.pragma library

// The apps offered in the installer, the welcome screen, and the Start menu, beside their European equivalent.
// What follows the equals sign is JSON: install-apps and the tests read it too.
const catalog = {
  "apps": {
    "gmail": {"name": "Gmail", "country": "us", "url": "https://mail.google.com", "icon": "internet-mail"},
    "proton-mail": {"name": "Proton Mail", "country": "ch", "id": "me.proton.Mail"},
    "outlook": {"name": "Outlook", "country": "us", "url": "https://outlook.live.com", "icon": "internet-mail"},
    "tuta": {"name": "Tuta", "country": "de", "id": "com.tutanota.Tutanota"},
    "microsoft-365": {"name": "Microsoft 365", "country": "us", "url": "https://www.office.com", "icon": "applications-office"},
    "libreoffice": {"name": "LibreOffice", "country": "de", "id": "org.libreoffice.LibreOffice"},
    "google-drive": {"name": "Google Drive", "country": "us", "url": "https://drive.google.com", "icon": "folder-cloud"},
    "kdrive": {"name": "kDrive", "country": "ch", "url": "https://kdrive.infomaniak.com", "icon": "folder-cloud"},
    "chrome": {"name": "Google Chrome", "country": "us", "id": "com.google.Chrome"},
    "vivaldi": {"name": "Vivaldi", "country": "no", "id": "com.vivaldi.Vivaldi"},
    "discord": {"name": "Discord", "country": "us", "id": "com.discordapp.Discord"},
    "element": {"name": "Element", "country": "gb", "id": "im.riot.Riot"},
    "whatsapp": {"name": "WhatsApp", "country": "us", "url": "https://web.whatsapp.com", "icon": "applications-internet"},
    "threema": {"name": "Threema", "country": "ch", "id": "ch.threema.threema-desktop"},
    "steam": {"name": "Steam", "country": "us", "id": "com.valvesoftware.Steam"},
    "gog": {"name": "GOG", "country": "pl", "id": "com.heroicgameslauncher.hgl"},
    "spotify": {"name": "Spotify", "country": "se", "id": "com.spotify.Client"},
    "youtube-music": {"name": "YouTube Music", "country": "us", "url": "https://music.youtube.com", "icon": "applications-multimedia"},
    "deezer": {"name": "Deezer", "country": "fr", "url": "https://www.deezer.com", "icon": "applications-multimedia"},
    "netflix": {"name": "Netflix", "country": "us", "url": "https://www.netflix.com", "icon": "applications-multimedia"},
    "arte": {"name": "ARTE", "country": "fr", "url": "https://www.arte.tv", "icon": "applications-multimedia"},
    "chatgpt": {"name": "ChatGPT", "country": "us", "url": "https://chatgpt.com", "icon": "applications-internet"},
    "le-chat": {"name": "Le Chat Mistral", "country": "fr", "url": "https://chat.mistral.ai", "icon": "applications-internet"},
    "zoom": {"name": "Zoom", "country": "us", "id": "us.zoom.Zoom"},
    "kmeet": {"name": "kMeet", "country": "ch", "url": "https://kmeet.infomaniak.com", "icon": "camera-web"},
    "bitwarden": {"name": "Bitwarden", "country": "us", "id": "com.bitwarden.desktop"},
    "proton-pass": {"name": "Proton Pass", "country": "ch", "id": "me.proton.Pass"}
  },
  "choices": [
    ["gmail", "proton-mail"], ["outlook", "tuta"], ["microsoft-365", "libreoffice"], ["google-drive", "kdrive"],
    ["chrome", "vivaldi"], ["discord", "element"], ["whatsapp", "threema"], ["steam", "gog"], ["spotify"], ["youtube-music", "deezer"],
    ["netflix", "arte"], ["chatgpt", "le-chat"], ["zoom", "kmeet"], ["bitwarden", "proton-pass"]
  ]
}
