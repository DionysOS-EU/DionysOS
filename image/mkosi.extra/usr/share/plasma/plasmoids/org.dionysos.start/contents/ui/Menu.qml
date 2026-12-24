import QtCore
import QtQuick
import DionysOS
import org.kde.coreaddons as KCoreAddons
import org.kde.kcmutils as KCM
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.private.sessions as Sessions
import "known.js" as Known

FocusScope {
    id: menu

    required property Item applet
    required property var t
    property bool listing: false // all apps
    readonly property bool searching: search.length > 0
    readonly property Item sheet: searching ? found : listing ? everything : home
    property Item sheetBefore: home
    readonly property Item view: searching ? (answer.lit ? answer : results) : listing ? all : pinned.lit || !recent.lit ? pinned : recent

    signal done()

    onSheetChanged: {
        // All apps are to the right of the first page. Results take its place.
        arrive.pages = [sheet];
        arrive.play(sheet === found || sheetBefore === found ? 0 : sheet === everything ? 1 : -1);
        sheetBefore = sheet;
    }
    Arrive { id: arrive; pages: [home] }

    Settings {
        id: offers
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/dionysosrc"
        category: "Apps"
        property bool europe: true
    }

    function open() {
        search.clear();
        listing = false;
        pinned.lit = recent.lit = false;
        pinned.positionViewAtBeginning();
        pinned.settle();
        recent.settle();
        search.forceActiveFocus();
        arrive.complete();
        strip.restart();
    }
    function move(dx, dy) {
        if (view.move(dx, dy) || listing) {
            return;
        }
        if (searching) {
            // Between the answer and the results.
            if (view === answer && dy > 0 && results.count) {
                answer.lit = false;
                results.choose(0);
            } else if (view === results && dy < 0 && answer.count) {
                results.lit = false;
                answer.choose(0);
            }
            return;
        }
        // Between the pinned apps and the recent files.
        if (view === pinned && dx + dy > 0 && recent.count) {
            pinned.lit = false;
            recent.choose(0);
        } else if (view === recent && dx + dy < 0) {
            recent.lit = false;
            pinned.choose(pinned.count - 1);
        }
    }
    // The row of an installed app in the list of all apps, or -1.
    function rowOf(entry) {
        for (let row = 0; row < all.count; row++) {
            if (all.model.data(all.model.index(row, 0), 259) === "applications:" + entry + ".desktop") {
                return row;
            }
        }
        return -1;
    }
    function find() {
        known.clear();
        const found = Known.answer(search.text);
        // An installed app is already among the results under its own name.
        if (found && !(found.kind === "install" && rowOf(found.id) >= 0)) {
            const icon = { web: "internet-web-browser", soon: "applications-games", closed: "applications-games", help: "help-about" }[found.kind];
            known.append({ display: found.app ?? found.name, description: t.known[found.kind].replace("%1", found.name),
                           decoration: icon ?? "plasmadiscover", entry: found.entry ?? found.id ?? "", store: found.id ?? "", url: found.url ?? "" });
        }
        // One quiet line under an app from elsewhere. A right click removes these lines for good.
        const catalog = Catalog.catalog;
        const pair = found && offers.europe && catalog.choices.find(choice => choice[1] && found.names.includes(catalog.apps[choice[0]].name));
        if (pair) {
            const app = catalog.apps[pair[1]];
            known.append({ display: app.name, description: t.known.european.replace("%1", found.name), decoration: app.icon ?? "plasmadiscover",
                           entry: "", store: app.id ?? "", url: app.url ?? "" });
        }
        answer.lit = false;
        results.lit = false;
        (known.count && (known.get(0).entry || known.get(0).url) ? answer : results).choose(0);
    }
    function back() {
        if (searching) {
            search.clear();
        } else if (listing) {
            listing = false;
        } else {
            done();
        }
    }

    Kicker.RootModel {
        id: root
        autoPopulate: false
        appletInterface: menu.applet
        appNameFormat: 0
        flat: true
        sorted: true
        showSeparators: false
        showTopLevelItems: true
        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        Component.onCompleted: {
            favoritesModel.initForClient("org.dionysos.start.pinned");
            if (!Plasmoid.configuration.pinned) {
                favoritesModel.portOldFavorites(Plasmoid.configuration.firstPinned);
                Plasmoid.configuration.pinned = true;
            }
            refresh();
        }
        onRefreshed: {
            for (let row = 0; row < count; row++) {
                const model = modelForRow(row);
                if (model && model.description === "KICKER_ALL_MODEL") {
                    all.model = model;
                }
            }
        }
    }
    Kicker.RunnerModel {
        id: runner
        appletInterface: menu.applet
        favoritesModel: root.favoritesModel
        mergeResults: true
        query: search.text
    }
    Kicker.RecentUsageModel {
        id: files
        favoritesModel: root.favoritesModel
        shownItems: Kicker.RecentUsageModel.OnlyDocs
    }
    KCoreAddons.KUser { id: user }
    Sessions.SessionManagement { id: session }

    Item {
        id: edge
        anchors { right: parent.right; rightMargin: -7 }
        y: -7
        width: menu.width + 14
        height: 20
        clip: true
        visible: Theme.painted

        Paint {
            anchors.right: parent.right
            width: menu.width + 14
            height: parent.height
            piece: "strip"
            // Only a decoration on the light menu: paler than the accent.
            color: Theme.dark ? Theme.accent : Qt.hsla(Theme.accent.hslHue, Theme.accent.hslSaturation, Theme.accent.hslLightness + 0.2, 1)
        }
        // Painted while the menu comes up.
        NumberAnimation { id: strip; target: edge; property: "width"; from: 0; to: menu.width + 14; duration: Theme.moves ? 340 : 0; easing.type: Easing.OutCubic }
    }

    component Title: Text {
        color: Theme.text
        font { family: Theme.font; pixelSize: 16; weight: Font.Bold }
    }

    TextField {
        id: search

        x: 28
        y: 34
        width: parent.width - 56
        height: 38
        leftPadding: 44
        focus: true
        font.pixelSize: 16
        placeholderText: menu.t.searchAll
        // It always has the focus: no ring.
        background: Rectangle { radius: height / 2; color: Theme.field; border { width: 1; color: Theme.edge } }
        onTextChanged: menu.find()

        Keys.onPressed: event => {
            const steps = { [Qt.Key_Up]: [0, -1], [Qt.Key_Down]: [0, 1], [Qt.Key_Left]: [-1, 0], [Qt.Key_Right]: [1, 0] };
            const step = steps[event.key];
            if (step && !(menu.searching && step[0])) {
                menu.move(step[0], step[1]);
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                if (menu.view.lit) {
                    menu.view.launch(menu.view.currentIndex);
                }
            } else if (event.key === Qt.Key_Escape) {
                menu.back();
            } else if (event.key === Qt.Key_Menu && menu.view.lit) {
                actions.show(menu.view, menu.view.currentIndex);
            } else {
                return;
            }
            event.accepted = true;
        }

        Symbol { x: 16; anchors.verticalCenter: parent.verticalCenter; width: 16; name: "magnifying-glass"; color: Theme.dim }
    }

    Item {
        id: page

        anchors { left: parent.left; right: parent.right; top: search.bottom; bottom: footer.top; leftMargin: 32; rightMargin: 32; topMargin: 24; bottomMargin: 12 }

        Item {
            id: home
            width: parent.width
            height: parent.height
            visible: menu.sheet === this

            Title { x: 26; y: 5; text: menu.t.pinned }
            PageButton { anchors.right: parent.right; anchors.rightMargin: 26; text: menu.t.all; onClicked: { menu.listing = true; all.choose(0); all.lit = false; search.forceActiveFocus(); } }
            Pages {
                id: pinned
                y: 38
                width: parent.width
                height: 2 * cellHeight
                cellWidth: Math.floor(width / 6)
                cellHeight: 88
                model: root.favoritesModel
                onLaunched: menu.done()
                onMenuAsked: index => actions.show(pinned, index)
                onLitChanged: if (lit) { recent.lit = false; }
            }
            Title { id: recentTitle; x: 26; y: pinned.y + pinned.height + 14; text: menu.t.recent }
            Text {
                x: 26
                anchors { top: recentTitle.bottom; topMargin: 12 }
                visible: recent.count === 0
                text: menu.t.noRecent
                color: Theme.dim
                font { family: Theme.font; pixelSize: 15 }
            }
            Pages {
                id: recent
                anchors { top: recentTitle.bottom; topMargin: 8 }
                width: parent.width
                height: Math.max(0, Math.min(2 * cellHeight, parent.height - y))
                cellWidth: Math.floor(width / 2)
                cellHeight: 54
                row: true
                detailed: true
                interactive: false
                model: files
                onLaunched: menu.done()
                onMenuAsked: index => actions.show(recent, index)
                onLitChanged: if (lit) { pinned.lit = false; }
            }
        }
        Item {
            id: everything
            width: parent.width
            height: parent.height
            visible: menu.sheet === this

            Title { x: 26; y: 5; text: menu.t.all }
            PageButton { anchors.right: parent.right; anchors.rightMargin: 26; back: true; text: menu.t.back; onClicked: { menu.listing = false; search.forceActiveFocus(); } }
            Pages {
                id: all
                anchors { fill: parent; topMargin: 42 }
                cellWidth: width
                cellHeight: 44
                row: true
                onLaunched: menu.done()
                onMenuAsked: index => actions.show(all, index)
            }
        }
        Item {
            id: found
            width: parent.width
            height: parent.height
            visible: menu.sheet === this

            Pages {
                id: answer
                width: parent.width
                height: count * cellHeight
                cellWidth: width
                cellHeight: 60
                row: true
                detailed: true
                interactive: false
                model: ListModel { id: known }
                run: index => {
                    const { entry, store, url } = known.get(index);
                    const row = entry ? menu.rowOf(entry) : -1;
                    if (row >= 0) {
                        return all.model.trigger(row, "", null);
                    }
                    return (url || store) !== "" && Qt.openUrlExternally(url || "appstream://" + store);
                }
                onLaunched: menu.done()
                onMenuAsked: index => actions.stop(index)
                onLitChanged: if (lit) { results.lit = false; }
            }
            Pages {
                id: results
                anchors { fill: parent; topMargin: answer.height + (known.count ? 8 : 0) }
                cellWidth: width
                cellHeight: 52
                row: true
                detailed: true
                model: runner.count ? runner.modelForRow(0) : null
                onLaunched: menu.done()
                onMenuAsked: index => actions.show(results, index)
                onLitChanged: if (lit) { answer.lit = false; }
            }
            Text {
                anchors.centerIn: parent
                visible: results.count === 0 && known.count === 0 && !patience.running
                text: menu.t.nothing
                color: Theme.dim
                font { family: Theme.font; pixelSize: 17 }
            }
            // The first results take a moment: do not claim that there are none.
            Timer { id: patience; interval: 900 }
            Connections { target: search; function onTextChanged() { patience.restart(); } }
        }
    }

    Item {
        id: footer

        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 62

        // A band of its own, down to the rounded corners.
        Rectangle { x: -7; width: parent.width + 14; height: parent.height + 7; bottomLeftRadius: 11; bottomRightRadius: 11; color: Theme.text; opacity: 0.045 }
        Rectangle { x: -7; width: parent.width + 14; height: 1; color: Theme.edge }
        Quiet {
            anchors { left: parent.left; leftMargin: 52; verticalCenter: parent.verticalCenter }
            symbol: "user-circle"
            text: menu.t.account + ", " + name.text
            onClicked: { menu.done(); KCM.KCMLauncher.openSystemSettings("kcm_users"); }
            Text {
                id: name
                x: 48
                anchors.verticalCenter: parent.verticalCenter
                text: user.fullName || user.loginName
                color: Theme.text
                font { family: Theme.font; pixelSize: 16; weight: Font.Medium }
            }
        }
        Quiet {
            anchors { right: parent.right; rightMargin: 96; verticalCenter: parent.verticalCenter }
            symbol: "lock"
            text: menu.t.lock
            onClicked: { menu.done(); session.lock(); }
        }
        Quiet {
            anchors { right: parent.right; rightMargin: 48; verticalCenter: parent.verticalCenter }
            symbol: "power"
            text: menu.t.power
            onClicked: { menu.done(); session.requestLogoutPrompt(); }
        }
    }

    // Right click: pin, then what the app itself offers.
    PlasmaExtras.Menu {
        id: actions

        property int count: 0

        function add(text, icon, run) {
            const item = entry.createObject(actions, { text: text, icon: icon });
            item.clicked.connect(run);
            addMenuItem(item);
            count++;
        }
        function stop(index) {
            if (offers.europe && index > 0) {
                clearMenuItems();
                add(menu.t.known.stop, "dialog-cancel", () => { offers.europe = false; menu.find(); });
                visualParent = answer.itemAtIndex(index);
                openRelative();
            }
        }
        function show(view, index) {
            clearMenuItems();
            count = 0;
            const model = view.model;
            const at = model.index(index, 0);
            const id = model.data(at, Kicker.AbstractModel?.FavoriteIdRole ?? 259);
            const kept = root.favoritesModel;
            if (id && kept.isFavorite(id)) {
                add(menu.t.unpin, "window-unpin", () => kept.removeFavorite(id));
            } else if (id) {
                add(menu.t.pin, "window-pin", () => kept.addFavorite(id));
            }
            // Plasma offers more, such as editing the entry: only these are useful here.
            const names = { addToTaskManager: menu.t.pinBar, manageApplication: menu.t.uninstall, _kicker_jumpListAction: "" };
            const tile = view.itemAtIndex(index)?.model;
            // Apps of the system cannot be removed, those of the store can.
            const removable = String(tile?.url).includes("/flatpak/");
            for (const action of tile?.actionList ?? []) {
                if (action.actionId in names && (action.actionId !== "manageApplication" || removable)) {
                    add(names[action.actionId] || action.text, action.icon, () => {
                        if (model.trigger(index, action.actionId, action.actionArgument)) {
                            menu.done();
                        }
                    });
                }
            }
            if (count) {
                visualParent = view.itemAtIndex(index);
                openRelative();
            }
        }

        placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
    }
    Component { id: entry; PlasmaExtras.MenuItem {} }
}
