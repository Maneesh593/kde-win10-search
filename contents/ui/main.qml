import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.milou as Milou
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    fullRepresentation: Item {
        id: bar

        readonly property var cfg: Plasmoid.configuration
        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        readonly property bool windowActive: Window.active

        property bool session: false
        readonly property bool collapsed: cfg.iconOnly && !session

        readonly property color fillColor: cfg.useThemeColors ? Kirigami.Theme.backgroundColor : cfg.backgroundColor
        readonly property color inkColor: cfg.useThemeColors ? Kirigami.Theme.textColor : cfg.textColor
        readonly property color idleBorder: cfg.useThemeColors ? Qt.alpha(Kirigami.Theme.textColor, 0.3) : cfg.borderColor
        readonly property color activeBorder: cfg.useThemeColors ? Kirigami.Theme.highlightColor : cfg.focusBorderColor
        readonly property int textPixels: cfg.fontSize > 0 ? cfg.fontSize
            : Math.max(11, Math.min(18, Math.round(box.height * 0.38)))

        Kirigami.Theme.colorSet: Kirigami.Theme.View
        Kirigami.Theme.inherit: false

        Layout.minimumWidth: vertical ? 0 : (collapsed ? cfg.barHeight : cfg.barWidth) + 2 * cfg.sideMargin
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: vertical ? Number.POSITIVE_INFINITY : Layout.minimumWidth
        Layout.minimumHeight: vertical ? cfg.barHeight : 0
        Layout.preferredHeight: cfg.barHeight
        Layout.fillHeight: !vertical

        function placeAnchor() {
            const panelOrigin = bar.mapFromItem(null, 0, 0);
            popupAnchor.x = vertical ? panelOrigin.x : box.x;
            popupAnchor.y = vertical ? box.y : panelOrigin.y;
            popupAnchor.width = vertical ? bar.Window.width : box.width;
            popupAnchor.height = vertical ? box.height : bar.Window.height;
        }
        onSessionChanged: if (session) placeAnchor()
        Connections {
            target: box
            function onWidthChanged() {
                if (bar.session) {
                    bar.placeAnchor();
                }
            }
        }

        function begin() {
            const containment = Plasmoid.containment;

            if (!windowActive && containment.status === PlasmaCore.Types.AcceptingInputStatus) {
                containment.status = PlasmaCore.Types.ActiveStatus;
            }
            session = true;
            Plasmoid.status = PlasmaCore.Types.AcceptingInputStatus;
            containment.status = PlasmaCore.Types.AcceptingInputStatus;

            Qt.callLater(() => input.forceActiveFocus());
        }

        function finish(restorePrevious) {
            if (!session) {
                return;
            }
            session = false;
            input.clear();
            input.focus = false;
            Plasmoid.containment.status = restorePrevious ? PlasmaCore.Types.PassiveStatus
                                                          : PlasmaCore.Types.ActiveStatus;
            Plasmoid.status = PlasmaCore.Types.PassiveStatus;
        }

        onWindowActiveChanged: if (!windowActive) finish(false)

        Connections {
            target: Plasmoid

            function onActivated() {
                if (bar.session && bar.windowActive) {
                    bar.finish(true);
                } else {
                    bar.begin();
                }
            }
        }

        Rectangle {
            id: box
            anchors.centerIn: parent
            width: Math.max(0, parent.width - 2 * bar.cfg.sideMargin)
            height: Math.min(bar.cfg.barHeight, parent.height)
            radius: Math.min(bar.cfg.cornerRadius, height / 2)
            color: Qt.alpha(bar.fillColor, bar.cfg.backgroundOpacity / 100)
            border.width: bar.cfg.borderWidth
            border.color: input.activeFocus ? bar.activeBorder : bar.idleBorder

            HoverHandler {
                cursorShape: bar.collapsed ? Qt.PointingHandCursor : Qt.IBeamCursor
            }
            PointHandler {
                acceptedButtons: Qt.LeftButton
                onActiveChanged: if (active) bar.begin()
            }

            Kirigami.Icon {
                id: icon
                visible: bar.cfg.showIcon || bar.cfg.iconOnly
                x: bar.collapsed ? Math.round((box.width - width) / 2) : Kirigami.Units.largeSpacing
                anchors.verticalCenter: parent.verticalCenter
                width: visible ? Math.min(Kirigami.Units.iconSizes.smallMedium, box.height * 0.6) : 0
                height: width
                source: "search-symbolic"
                fallback: "system-search"
                isMask: true
                color: bar.inkColor
            }

            TextInput {
                id: input
                visible: !bar.collapsed
                anchors.left: icon.right
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.leftMargin: Kirigami.Units.largeSpacing
                anchors.rightMargin: Kirigami.Units.largeSpacing
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                activeFocusOnTab: true
                selectByMouse: true
                color: bar.inkColor
                selectionColor: Kirigami.Theme.highlightColor
                selectedTextColor: Kirigami.Theme.highlightedTextColor
                font.family: Kirigami.Theme.defaultFont.family
                font.pixelSize: bar.textPixels
                Accessible.name: bar.cfg.placeholderText

                onTextChanged: results.setQueryString(text)

                onActiveFocusChanged: {
                    if (activeFocus && bar.windowActive) {
                        bar.session = true;
                    } else if (!activeFocus) {
                        leaveCheck.restart();
                    }
                }

                PointHandler {
                    acceptedButtons: Qt.LeftButton
                    onActiveChanged: if (active) bar.begin()
                }

                Timer {
                    id: leaveCheck
                    interval: 100
                    onTriggered: {
                        if (!input.activeFocus && bar.windowActive && bar.session) {
                            bar.session = false;
                            input.clear();
                            Plasmoid.status = PlasmaCore.Types.PassiveStatus;
                        }
                    }
                }

                Keys.onPressed: event => {
                    switch (event.key) {
                    case Qt.Key_Escape:
                        if (text !== "") {
                            clear();
                        } else {
                            bar.finish(true);
                        }
                        break;
                    case Qt.Key_Return:
                    case Qt.Key_Enter:
                        if (text !== "") {
                            results.runCurrentIndex(event);
                        }
                        break;
                    case Qt.Key_Tab:
                        if (text === "") {
                            return;
                        }
                        if (!results.currentItem || !results.currentItem.activateNextAction()) {
                            results.incrementCurrentIndex();
                        }
                        break;
                    case Qt.Key_Backtab:
                        if (text === "") {
                            return;
                        }
                        if (!results.currentItem || !results.currentItem.activatePreviousAction()) {
                            results.decrementCurrentIndex();
                        }
                        break;
                    case Qt.Key_Up:
                    case Qt.Key_Down:
                    case Qt.Key_PageUp:
                    case Qt.Key_PageDown:
                        results.navigationKeyHandler(event);
                        break;
                    default:
                        return;
                    }
                    event.accepted = true;
                }

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    visible: input.text === "" && input.preeditText === ""
                    text: bar.cfg.placeholderText
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Qt.alpha(bar.inkColor, 0.65)
                    font: input.font
                }
            }
        }

        Item {
            id: popupAnchor
        }

        PlasmaCore.Dialog {
            id: popup
            type: PlasmaCore.Dialog.Dock
            flags: Qt.WindowDoesNotAcceptFocus
            location: Plasmoid.location
            visualParent: popupAnchor
            backgroundHints: !bar.cfg.popupUseTheme ? PlasmaCore.Dialog.NoBackground
                : (Plasmoid.containmentDisplayHints & PlasmaCore.Types.ContainmentPrefersOpaqueBackground)
                    ? PlasmaCore.Dialog.SolidBackground : PlasmaCore.Dialog.StandardBackground
            visible: bar.session && input.text !== ""

            mainItem: Item {
                width: Math.min(bar.cfg.popupWidth, Screen.width - Kirigami.Units.gridUnit * 2)
                height: Math.min(bar.cfg.popupMaxHeight, Screen.height * 0.8,
                                 Math.max(Kirigami.Units.gridUnit * 3,
                                          results.contentHeight + 2 * results.anchors.margins))

                Kirigami.Theme.colorSet: Kirigami.Theme.Window
                Kirigami.Theme.inherit: false

                Rectangle {
                    anchors.fill: parent
                    visible: !bar.cfg.popupUseTheme
                    radius: bar.cfg.popupRadius
                    color: Qt.alpha(Kirigami.Theme.backgroundColor, bar.cfg.popupOpacity / 100)
                    border.width: 1
                    border.color: Qt.alpha(Kirigami.Theme.textColor, 0.2)
                }

                Milou.ResultsView {
                    id: results
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.smallSpacing
                    clip: true
                    queryField: input
                    limit: bar.cfg.resultLimit
                    reversed: bar.cfg.reverseResults && Plasmoid.location === PlasmaCore.Types.BottomEdge
                    onActivated: bar.finish(false)
                    onUpdateQueryString: (text, cursorPosition) => {
                        input.text = text;
                        input.cursorPosition = cursorPosition;
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: results.count === 0 && !results.querying
                    text: i18n("No results")
                    color: Kirigami.Theme.disabledTextColor
                    font: Kirigami.Theme.defaultFont
                }
            }
        }
    }
}
