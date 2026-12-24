.pragma library

const en = {
    title: "Appearance", left: "Menu on the left", paint: "Painted touch", motion: "Animations", dark: "Dark", light: "Light",
    fromPicture: "Automatic", picture: "Theme", size: "Size of text and icons", mine: "My photo",
    countries: {
        at: "Austria", be: "Belgium", bg: "Bulgaria", hr: "Croatia", cy: "Cyprus", cz: "Czechia", dk: "Denmark", ee:
        "Estonia", fi: "Finland", fr: "France", de: "Germany", gr: "Greece", hu: "Hungary", ie: "Ireland", it:
        "Italy", lv: "Latvia", lt: "Lithuania", lu: "Luxembourg", mt: "Malta", nl: "Netherlands", pl: "Poland", pt:
        "Portugal", ro: "Romania", sk: "Slovakia", si: "Slovenia", es: "Spain", se: "Sweden", no: "Norway", ch:
        "Switzerland", gb: "United Kingdom", ua: "Ukraine", is: "Iceland",
    },
};

const fr = {
    title: "Apparence", left: "Menu à gauche", paint: "Touche peinte", motion: "Animations", dark: "Sombre", light: "Clair",
    fromPicture: "Automatique", picture: "Thème", size: "Taille du texte et des icônes", mine: "Ma photo",
    countries: {
        at: "Autriche", be: "Belgique", bg: "Bulgarie", hr: "Croatie", cy: "Chypre", cz: "Tchéquie", dk: "Danemark",
        ee: "Estonie", fi: "Finlande", fr: "France", de: "Allemagne", gr: "Grèce", hu: "Hongrie", ie: "Irlande", it:
        "Italie", lv: "Lettonie", lt: "Lituanie", lu: "Luxembourg", mt: "Malte", nl: "Pays-Bas", pl: "Pologne", pt:
        "Portugal", ro: "Roumanie", sk: "Slovaquie", si: "Slovénie", es: "Espagne", se: "Suède", no: "Norvège", ch:
        "Suisse", gb: "Royaume-Uni", ua: "Ukraine", is: "Islande",
    },
};

function forLanguage(name) {
    return name.startsWith("fr") ? fr : en;
}
