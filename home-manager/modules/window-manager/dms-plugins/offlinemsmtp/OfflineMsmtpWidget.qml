import QtQuick
import Quickshell
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    property bool sendEnabled: false
    property int unsentCount: 0
    readonly property bool hasUnsent: unsentCount > 0
    readonly property color pillContentColor: {
        if (root.hasUnsent)
            return Theme.onError
        return root.sendEnabled ? Theme.primary : Theme.surfaceVariantText
    }
    // The red unsent background washes out the color difference between the
    // enabled and disabled states, so the icon shape carries the state too.
    readonly property string pillIconName: root.sendEnabled ? "send" : "cancel_schedule_send"

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.checkStatus()
    }

    // Prints "<send enabled 0|1> <number of queued messages>". offlinemsmtp
    // stores one file per queued message in its outbox and uses dotfiles for
    // messages that are still being written.
    function checkStatus() {
        Proc.runCommand(
            "offlinemsmtp.checkStatus",
            ["sh", "-c",
             "if test -f \"$HOME/tmp/offlinemsmtp-sendmail\"; then e=1; else e=0; fi; "
             + "n=$(find \"$HOME/.offlinemsmtp-outbox\" -maxdepth 1 -type f ! -name '.*' 2>/dev/null | wc -l); "
             + "echo \"$e $n\""],
            function(stdout, exitCode) {
                const parts = stdout.trim().split(/\s+/)
                root.sendEnabled = parts[0] === "1"
                root.unsentCount = parseInt(parts[1]) || 0
            },
            100
        )
    }

    function toggle() {
        if (root.sendEnabled) {
            Quickshell.execDetached(["sh", "-c", "rm -f \"$HOME/tmp/offlinemsmtp-sendmail\""])
        } else {
            Quickshell.execDetached(["sh", "-c", "mkdir -p \"$HOME/tmp\" && touch \"$HOME/tmp/offlinemsmtp-sendmail\""])
        }
        root.sendEnabled = !root.sendEnabled
    }

    // The bar pill that hosts the content does not expose its background to
    // plugins directly, so find it by walking up to the item with fillColor.
    function findPill(item) {
        for (let p = item ? item.parent : null; p; p = p.parent) {
            if (p.fillColor !== undefined)
                return p
        }
        return null
    }

    pillClickAction: () => { root.toggle() }

    horizontalBarPill: Component {
        Item {
            id: hContent
            property var pill: null
            implicitWidth: hRow.implicitWidth
            implicitHeight: hRow.implicitHeight

            Component.onCompleted: pill = root.findPill(hContent)

            Binding {
                target: hContent.pill
                property: "fillColor"
                value: Theme.error
                when: root.hasUnsent && hContent.pill !== null
            }

            Row {
                id: hRow
                anchors.centerIn: parent
                spacing: Theme.spacingXS

                DankIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: root.pillIconName
                    size: Theme.barIconSize(root.barThickness, -4)
                    color: root.pillContentColor
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.hasUnsent
                    text: root.unsentCount
                    font.pixelSize: Theme.barTextSize(root.barThickness, root.barConfig?.fontScale, root.barConfig?.maximizeWidgetText)
                    color: root.pillContentColor
                }
            }
        }
    }

    verticalBarPill: Component {
        Item {
            id: vContent
            property var pill: null
            implicitWidth: vColumn.implicitWidth
            implicitHeight: vColumn.implicitHeight + Theme.spacingM * 2

            Component.onCompleted: pill = root.findPill(vContent)

            Binding {
                target: vContent.pill
                property: "fillColor"
                value: Theme.error
                when: root.hasUnsent && vContent.pill !== null
            }

            Column {
                id: vColumn
                anchors.centerIn: parent
                spacing: Theme.spacingXS

                DankIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    name: root.pillIconName
                    size: Theme.barIconSize(root.barThickness, -4)
                    color: root.pillContentColor
                }

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.hasUnsent
                    text: root.unsentCount
                    font.pixelSize: Theme.barTextSize(root.barThickness, root.barConfig?.fontScale, root.barConfig?.maximizeWidgetText)
                    color: root.pillContentColor
                }
            }
        }
    }
}
