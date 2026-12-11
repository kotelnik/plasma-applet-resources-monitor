import QtQuick 2.2
import QtQuick.Controls 1.3
import QtQuick.Layouts 1.1
import org.kde.plasma.components 2.0 as PlasmaComponents

Item {
    
    property alias cfg_updateInterval: updateIntervalSpinBox.value
    property alias cfg_showCpuMonitor: showCpuMonitor.checked
    property alias cfg_showClock: showClock.checked
    property alias cfg_showRamMonitor: showRamMonitor.checked
    property alias cfg_showRamPercentage: showRamPercentage.checked
    property alias cfg_showSwap: showSwap.checked
    property alias cfg_verticalLayout: verticalLayout.checked
    property alias cfg_enableHints: enableHints.checked
    property alias cfg_enableShadows: enableShadows.checked
    property alias cfg_ramDataSource: ramDataSource.currentIndex

    GridLayout {
        Layout.fillWidth: true
        columns: 2
        
        Label {
            text: i18n('Update interval:')
            Layout.alignment: Qt.AlignRight
        }
        SpinBox {
            id: updateIntervalSpinBox
            decimals: 1
            stepSize: 0.1
            minimumValue: 0.1
            suffix: i18nc('Abbreviation for seconds', 's')
        }
        
        Item {
            width: 2
            height: 10
            Layout.columnSpan: 2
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
