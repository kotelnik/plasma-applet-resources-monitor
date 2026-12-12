import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents

Item {
    
    property alias cfg_updateInterval: updateIntervalProxy.value
    property alias cfg_graphGranularity: graphGranularitySpinBox.value
    property alias cfg_graphBarSpacing: graphBarSpacingProxy.value
    property alias cfg_showCpuMonitor: showCpuMonitor.checked
    property alias cfg_showClock: showClock.checked
    property alias cfg_showRamMonitor: showRamMonitor.checked
    property alias cfg_showRamPercentage: showRamPercentage.checked
    property alias cfg_showSwap: showSwap.checked
    property alias cfg_verticalLayout: verticalLayout.checked
    property alias cfg_enableHints: enableHints.checked
    property alias cfg_enableShadows: enableShadows.checked
    property alias cfg_ramDataSource: ramDataSource.currentIndex

    QtObject {
        id: updateIntervalProxy
        property real value: 1.0
    }

    QtObject {
        id: graphBarSpacingProxy
        property real value: 0.0
    }

    GridLayout {
        anchors.fill: parent
        columns: 2
        
        Label {
            text: i18n('Update interval:')
            Layout.alignment: Qt.AlignRight
        }
        SpinBox {
            id: updateIntervalSpinBox
            from: 1
            to: 600
            stepSize: 1
            value: Math.round(updateIntervalProxy.value * 10)
            onValueChanged: updateIntervalProxy.value = value / 10
            textFromValue: function(value) {
                return (value / 10).toFixed(1) + ' ' + i18nc('Abbreviation for seconds', 's')
            }
            valueFromText: function(text) {
                return parseFloat(text) * 10
            }
        }
        
        Item {
            width: 2
            height: 10
            Layout.columnSpan: 2
        }

        Label {
            text: i18n('Number of graph bars:')
            Layout.alignment: Qt.AlignRight
        }
        SpinBox {
            id: graphGranularitySpinBox
            from: 1
            to: 60
        }

        Label {
            text: i18n('Gap between bars (pixels):')
            Layout.alignment: Qt.AlignRight
        }
        SpinBox {
            id: graphBarSpacingSpinBox
            from: 0
            to: 50
            stepSize: 1
            value: Math.round(graphBarSpacingProxy.value * 10)
            onValueChanged: graphBarSpacingProxy.value = value / 10
            textFromValue: function(value) {
                return (value / 10).toFixed(1)
            }
            valueFromText: function(text) {
                return Math.round(parseFloat(text) * 10)
            }
        }
        
        CheckBox {
            id: showCpuMonitor
            Layout.columnSpan: 2
            text: i18n('Show CPU monitor')
        }
        
        CheckBox {
            id: showClock
            Layout.columnSpan: 2
            text: i18n('Show clock')
            enabled: showCpuMonitor.checked
        }
        
        CheckBox {
            id: showRamMonitor
            Layout.columnSpan: 2
            text: i18n('Show RAM monitor')
        }
        
        CheckBox {
            id: showRamPercentage
            Layout.columnSpan: 2
            text: i18n('Show RAM usage in percentage')
            enabled: showRamMonitor.checked
        }
        
        CheckBox {
            id: showSwap
            Layout.columnSpan: 2
            text: i18n('Show virtual memory')
            enabled: showRamMonitor.checked
        }
        
        Item {
            width: 2
            height: 10
            Layout.columnSpan: 2
        }
        
        CheckBox {
            id: verticalLayout
            Layout.columnSpan: 2
            text: i18n('Vertical layout')
        }
        
        CheckBox {
            id: enableHints
            Layout.columnSpan: 2
            text: i18n('Enable hints')
        }

        CheckBox {
            id: enableShadows
            Layout.columnSpan: 2
            text: i18n('Drop shadows')
        }

        Label {
            text: i18n('RAM data source:')
            Layout.alignment: Qt.AlignRight
        }
        PlasmaComponents.ComboBox {
            id: ramDataSource
            Layout.fillWidth: true
            model: [i18n('KSysGuard sensor'), i18n('top command')]
        }

    }
    
}
