.pragma library

const en = {
    known: "What you know", european: "European equivalent", offer: "Offer a European equivalent",
    states: { installing: "Installing…", installed: "Installed", failed: "Failed, try again in the Store" },
    countries: { ch: "Switzerland", de: "Germany", fr: "France", gb: "United Kingdom", no: "Norway", pl: "Poland", se: "Sweden", us: "United States" },
};
const fr = {
    known: "Ce que vous connaissez", european: "Équivalent européen", offer: "Proposer un équivalent européen",
    states: { installing: "Installation…", installed: "Installé", failed: "Échec, réessayez dans le Magasin" },
    countries: { ch: "Suisse", de: "Allemagne", fr: "France", gb: "Royaume-Uni", no: "Norvège", pl: "Pologne", se: "Suède", us: "États-Unis" },
};

function forLanguage(name) {
    return name.startsWith("fr") ? fr : en;
}
