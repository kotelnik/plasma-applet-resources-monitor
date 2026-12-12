/*
 * Copyright 2015  Martin Kotelnik <clearmartin@seznam.cz>
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License as
 * published by the Free Software Foundation; either version 2 of
 * the License, or (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http: //www.gnu.org/licenses/>.
 */
import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.plasma.plasma5support 2.0 as Plasma5Support
import org.kde.ksysguard.sensors 1.0 as Sensors

PlasmoidItem {
    id: main

    preferredRepresentation: plasmoid.formFactor === PlasmaCore.Types.Planar
        ? fullRepresentation
        : compactRepresentation

    compactRepresentation: Item {
        implicitWidth: 103
        implicitHeight: 52
        Layout.minimumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight

        PlasmaComponents.Label {
            x: 4
            y: 3
            text: Math.round(main.totalCpuLoad * 100) + '%'
            color: Kirigami.Theme.textColor
            font.pixelSize: 9
            visible: main.showCpuMonitor
        }

        PlasmaComponents.Label {
            x: parent.width - width - 4
            y: 3
            text: main.getHumanReadableMemory(main.ramUsedBytes)
            color: Kirigami.Theme.textColor
            font.pixelSize: 9
            visible: main.showRamMonitor
        }

        HistoryGraph {
            x: 4
            y: 13
            width: (parent.width - 13) / 2
            height: parent.height - 17
            listViewModel: cpuGraphModel
            barColor: Kirigami.Theme.highlightColor
            graphGranularity: main.graphGranularity
            barSpacing: main.graphBarSpacing
            visible: main.showCpuMonitor
        }

        HistoryGraph {
            x: parent.width - width - 4
            y: 13
            width: (parent.width - 13) / 2
            height: parent.height - 17
            listViewModel: ramGraphModel
            barColor: Kirigami.Theme.highlightColor
            graphGranularity: main.graphGranularity
            barSpacing: main.graphBarSpacing
            visible: main.showRamMonitor
        }

    }
    
    property bool vertical: (plasmoid.formFactor == PlasmaCore.Types.Vertical)
    
    property bool verticalLayout: plasmoid.configuration.verticalLayout
    property bool showCpuMonitor: plasmoid.configuration.showCpuMonitor
    property bool showClock: plasmoid.configuration.showClock
    property bool showRamMonitor: plasmoid.configuration.showRamMonitor
    property bool showRamPercentage: plasmoid.configuration.showRamPercentage
    property int ramDataSource: plasmoid.configuration.ramDataSource
    property bool showSwap: plasmoid.configuration.showSwap
    property bool enableHints: plasmoid.configuration.enableHints
    property bool enableShadows: plasmoid.configuration.enableShadows

    property double totalCpuLoad: 0
    property int averageCpuClock: 0
    property double ramUsedBytes: 0
    property double ramUsedProportion: 0
    property double swapUsedBytes: 0
    property double swapUsedProportion: 0
    
    property int itemMargin: 5
    property double parentWidth: parent === null ? 0 : parent.width
    property double parentHeight: parent === null ? 0 : parent.height
    property double itemWidth:  vertical ? ( verticalLayout ? parentWidth : (parentWidth - itemMargin) / 2 ) : ( verticalLayout ? (parentHeight - itemMargin) / 2 : parentHeight )
    property double itemHeight: itemWidth
    property double fontPixelSize: itemHeight * 0.26
    property real graphBarSpacing: Math.max(0, Math.min(5, plasmoid.configuration.graphBarSpacing))
    property int graphGranularity: Math.max(1, Math.min(60, plasmoid.configuration.graphGranularity))
    
    property color warningColor: Qt.tint(Kirigami.Theme.textColor, '#60FF0000')
    property string textFontFamily: Kirigami.Theme.defaultFont.family
    
    property double widgetWidth:  showCpuMonitor && showRamMonitor && !verticalLayout ? itemWidth*2 + itemMargin : itemWidth
    property double widgetHeight: showCpuMonitor && showRamMonitor &&  verticalLayout ? itemWidth*2 + itemMargin : itemWidth
    
    Layout.preferredWidth:  widgetWidth
    Layout.maximumWidth: widgetWidth
    Layout.preferredHeight: widgetHeight
    Layout.maximumHeight: widgetHeight
    implicitWidth: widgetWidth
    implicitHeight: widgetHeight
    
    Item {
        id: sensorContainer
        visible: showCpuMonitor || showRamMonitor

        Sensors.Sensor {
            id: cpuLoadSensor
            sensorId: "cpu/all/usage"
            enabled: showCpuMonitor
            updateRateLimit: plasmoid.configuration.updateInterval * 1000
            onValueChanged: {
                totalCpuLoad = Number(value) / 100
                allUsageProportionChanged()
            }
        }

        Sensors.Sensor {
            id: cpuClockSensor
            sensorId: "cpu/all/averageFrequency"
            enabled: showCpuMonitor && showClock
            updateRateLimit: plasmoid.configuration.updateInterval * 1000
            onValueChanged: {
                averageCpuClock = parseInt(value)
                allUsageProportionChanged()
            }
        }

        Sensors.Sensor {
            id: ramUsedSensor
            sensorId: "memory/physical/used"
            enabled: showRamMonitor && ramDataSource === 0
            updateRateLimit: plasmoid.configuration.updateInterval * 1000
            onValueChanged: {
                ramUsedBytes = Number(value)
                updateMemoryUsage()
            }
        }

        Sensors.Sensor {
            id: ramPercentSensor
            sensorId: "memory/physical/usedPercent"
            enabled: showRamMonitor && ramDataSource === 0
            updateRateLimit: plasmoid.configuration.updateInterval * 1000
            onValueChanged: updateMemoryUsage()
        }

        Sensors.Sensor {
            id: ramTotalSensor
            sensorId: "memory/physical/total"
            enabled: showRamMonitor && ramDataSource === 0
            updateRateLimit: plasmoid.configuration.updateInterval * 1000
            onValueChanged: updateMemoryUsage()
        }

        Sensors.Sensor {
            id: swapUsedSensor
            sensorId: "memory/swap/used"
            enabled: showRamMonitor && showSwap
            updateRateLimit: plasmoid.configuration.updateInterval * 1000
            onValueChanged: {
                swapUsedBytes = Number(value)
                updateSwapUsage()
            }
        }

        Sensors.Sensor {
            id: swapTotalSensor
            sensorId: "memory/swap/total"
            enabled: showRamMonitor && showSwap
            updateRateLimit: plasmoid.configuration.updateInterval * 1000
            onValueChanged: updateSwapUsage()
        }
    }

    Plasma5Support.DataSource {
        id: ramTopSource
        engine: "executable"
        connectedSources: []
        onNewData: {
            if (sourceName) {
                parseTopMemory(data.stdout)
            }
        }
    }

    Timer {
        id: ramTopTimer
        interval: plasmoid.configuration.updateInterval * 1000
        repeat: true
        running: showRamMonitor && ramDataSource === 1
        triggeredOnStart: true
        onTriggered: executeTopCommand()
    }

    Timer {
        id: graphUpdateTimer
        interval: plasmoid.configuration.updateInterval * 1000
        repeat: true
        running: showCpuMonitor || showRamMonitor
        triggeredOnStart: true
        onTriggered: updateGraphData()
    }

    property string ramTopCommand: "/usr/bin/env LC_ALL=C /usr/bin/top -bn1 -w 512"

    function executeTopCommand() {
        if (!ramTopSource) {
            return
        }
        ramTopSource.disconnectSource(ramTopCommand)
        ramTopSource.connectSource(ramTopCommand)
    }

    function parseTopMemory(output) {
        if (!output) {
            return
        }

        var lines = String(output).split('\n')
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i]
            if (!/[A-Za-z]*Mem\s*:/.test(line)) {
                continue
            }

            var totalMatch = line.match(/([0-9]+(?:\.[0-9]+)?)\s*(?:[KMGT]i?B)?\s+total/i)
            var usedMatch = line.match(/([0-9]+(?:\.[0-9]+)?)\s*(?:[KMGT]i?B)?\s+used/i)
            if (!totalMatch || !usedMatch) {
                continue
            }

            var unitMatch = line.match(/([KMGT]i?B)\s+Mem/i)
            var unit = 1024
            if (unitMatch) {
                var unitName = unitMatch[1].toLowerCase()
                if (unitName.indexOf('g') === 0) {
                    unit = 1024 * 1024 * 1024
                } else if (unitName.indexOf('m') === 0) {
                    unit = 1024 * 1024
                } else {
                    unit = 1024
                }
            } else if (/Mem\s*:/.test(line) && /KiB/.test(lines.join(' '))) {
                unit = 1024
            }

            ramUsedBytes = Number(usedMatch[1]) * unit
            var ramTotalBytes = Number(totalMatch[1]) * unit
            ramUsedProportion = ramTotalBytes > 0
                ? ramUsedBytes / ramTotalBytes
                : 0
            allUsageProportionChanged()
            return
        }
    }

    function updateMemoryUsage() {
        var percent = Number(ramPercentSensor.value)
        var used = Number(ramUsedSensor.value)
        var total = Number(ramTotalSensor.value)

        ramUsedBytes = isNaN(used) ? ramUsedBytes : used
        if (!isNaN(percent) && percent > 0) {
            ramUsedProportion = percent / 100
        } else if (!isNaN(total) && total > 0 && !isNaN(ramUsedBytes)) {
            ramUsedProportion = ramUsedBytes / total
        } else {
            ramUsedProportion = 0
        }
        allUsageProportionChanged()
    }

    function updateSwapUsage() {
        var used = Number(swapUsedSensor.value)
        var total = Number(swapTotalSensor.value)

        swapUsedBytes = isNaN(used) ? swapUsedBytes : used
        if (!isNaN(used) && !isNaN(total) && total > 0) {
            swapUsedProportion = used / total
        } else {
            swapUsedProportion = 0
        }
        allUsageProportionChanged()
    }
    
    ListModel {
        id: cpuGraphModel
    }
    
    ListModel {
        id: ramGraphModel
    }
    
    ListModel {
        id: swapGraphModel
    }

    onGraphGranularityChanged: resizeGraphModels()
    Component.onCompleted: resizeGraphModels()
    
    function getHumanReadableMemory(memBytes) {
        var bytes = Number(memBytes)
        if (isNaN(bytes) || bytes <= 0) {
            return '0M'
        }
        if (bytes >= 1024 * 1024 * 1024) {
            return (Math.round(bytes / (1024 * 1024 * 1024) * 100) / 100) + 'G'
        }
        if (bytes >= 1024 * 1024) {
            return Math.round(bytes / (1024 * 1024)) + 'M'
        }
        var megaBytes = bytes / 1024
        if (megaBytes <= 1024) {
            return Math.round(megaBytes) + 'M'
        }
        return (Math.round(megaBytes / 1024 * 100) / 100) + 'G'
    }
    
    function getHumanReadableClock(clockMhz) {
        var clockNumber = clockMhz
        if (clockNumber < 1000) {
            return clockNumber + 'MHz'
        }
        clockNumber = clockNumber / 1000
        var floatingPointCount = 100
        if (clockNumber >= 10) {
            floatingPointCount = 10
        }
        return Math.round(clockNumber * floatingPointCount) / floatingPointCount + 'GHz'
    }
    
    function allUsageProportionChanged() {
        
        var totalCpuProportion = totalCpuLoad
        var totalRamProportion = ramUsedProportion
        var totalSwapProportion = showSwap ? swapUsedProportion : 0
        
        cpuPercentText.text = Math.round(totalCpuProportion * 100) + '%'
        cpuPercentText.color = totalCpuProportion > 0.9 ? warningColor : Kirigami.Theme.textColor
        averageClockText.text = getHumanReadableClock(averageCpuClock)
        
        ramPercentText.text = showRamPercentage
            ? Math.round(totalRamProportion * 100) + '%'
            : getHumanReadableMemory(ramUsedBytes)
        ramPercentText.color = totalRamProportion > 0.9 ? warningColor : Kirigami.Theme.textColor
        swapPercentText.text = getHumanReadableMemory(swapUsedBytes)
        swapPercentText.color = totalSwapProportion > 0.9 ? warningColor : Kirigami.Theme.textColor
        swapPercentText.visible = showSwap && !swapInfoText.visible && totalSwapProportion > 0

    }

    function updateGraphData() {
        if (showCpuMonitor) {
            addGraphData(cpuGraphModel, totalCpuLoad, graphGranularity)
        }
        if (showRamMonitor) {
            addGraphData(ramGraphModel, ramUsedProportion, graphGranularity)
            if (showSwap) {
                addGraphData(swapGraphModel, swapUsedProportion, graphGranularity)
            }
        }
    }
    
    function addGraphData(model, graphItemProportion, graphGranularity) {
        resizeGraphModel(model, graphGranularity)
        var newItem = {
            'graphItemProportion': graphItemProportion
        }
        
        model.append(newItem)
        model.remove(0)
    }

    function resizeGraphModels() {
        if (cpuGraphModel && ramGraphModel && swapGraphModel) {
            resizeGraphModel(cpuGraphModel, graphGranularity)
            resizeGraphModel(ramGraphModel, graphGranularity)
            resizeGraphModel(swapGraphModel, graphGranularity)
        }
    }

    function resizeGraphModel(model, targetCount) {
        while (model.count > targetCount) {
            model.remove(0)
        }
        while (model.count < targetCount) {
            model.insert(0, {
                'graphItemProportion': 0
            })
        }
    }

    onShowClockChanged: {
        averageClockText.visible = showClock
    }
    
    Item {
        id: cpuMonitor
        width: itemWidth
        height: itemHeight
        
        visible: showCpuMonitor
        
        HistoryGraph {
            anchors.fill: parent
            listViewModel: cpuGraphModel
            barColor: Kirigami.Theme.highlightColor
            graphGranularity: main.graphGranularity
            barSpacing: main.graphBarSpacing
        }
        
        Item {
            id: cpuTextContainer
            anchors.fill: parent
            
            PlasmaComponents.Label {
                id: cpuInfoText
                anchors.right: parent.right
                verticalAlignment: Text.AlignTop
                text: 'CPU'
                color: Kirigami.Theme.highlightColor
                font.pixelSize: fontPixelSize
                visible: false
            }
            
            PlasmaComponents.Label {
                id: cpuPercentText
                anchors.right: parent.right
                verticalAlignment: Text.AlignTop
                text: '...'
                font.pixelSize: fontPixelSize
            }
            
            PlasmaComponents.Label {
                id: averageClockText
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                font.pixelSize: fontPixelSize
                visible: showClock
            }
            
            PlasmaComponents.Label {
                id: averageClockInfoText
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                font.pixelSize: fontPixelSize
                text: 'Clock'
                visible: false
            }
        
        }
        
        DropShadow {
        	visible: enableShadows
            anchors.fill: cpuTextContainer
            radius: 3
            samples: 8
            spread: 0.8
            fast: true
            color: Kirigami.Theme.backgroundColor
            source: cpuTextContainer
        }
        
        MouseArea {
            anchors.fill: parent
            hoverEnabled: enableHints
            
            onEntered: {
                cpuInfoText.visible = true
                cpuPercentText.visible = false
                averageClockInfoText.visible = showClock && true
                averageClockText.visible = false
            }
            
            onExited: {
                cpuInfoText.visible = false
                cpuPercentText.visible = true
                averageClockInfoText.visible = false
                averageClockText.visible = showClock && true
            }
        }
    }
    
    Item {
        id: ramMonitor
        width: itemWidth
        height: itemHeight
        anchors.left: parent.left
        anchors.leftMargin: showCpuMonitor && !verticalLayout ? itemWidth + itemMargin : 0
        anchors.top: parent.top
        anchors.topMargin: showCpuMonitor && verticalLayout ? itemWidth + itemMargin : 0
        
        visible: showRamMonitor
        
        HistoryGraph {
            listViewModel: ramGraphModel
            barColor: Kirigami.Theme.highlightColor
            graphGranularity: main.graphGranularity
            barSpacing: main.graphBarSpacing
        }
        
        HistoryGraph {
            listViewModel: swapGraphModel
            barColor: '#FF0000'
            visible: showSwap
            graphGranularity: main.graphGranularity
            barSpacing: main.graphBarSpacing
        }
        
        Item {
            id: ramTextContainer
            anchors.fill: parent
            
            PlasmaComponents.Label {
                id: ramInfoText
                text: 'RAM'
                color: Kirigami.Theme.highlightColor
                font.pixelSize: fontPixelSize
                anchors.right: parent.right
                verticalAlignment: Text.AlignTop
                visible: false
            }
            
            PlasmaComponents.Label {
                id: ramPercentText
                anchors.right: parent.right
                verticalAlignment: Text.AlignTop
                text: '...'
                font.pixelSize: fontPixelSize
            }
            
            PlasmaComponents.Label {
                id: swapPercentText
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                font.pixelSize: fontPixelSize
                visible: showSwap
            }
            
            PlasmaComponents.Label {
                id: swapInfoText
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                color: '#FF0000'
                font.pixelSize: fontPixelSize
                text: 'Swap'
                visible: false
            }
            
        }
        
        DropShadow {
            visible: enableShadows
            anchors.fill: ramTextContainer
            radius: 3
            samples: 8
            spread: 0.8
            fast: true
            color: Kirigami.Theme.backgroundColor
            source: ramTextContainer
        }
        
        MouseArea {
            anchors.fill: parent
            hoverEnabled: enableHints
            
            onEntered: {
                ramInfoText.visible = true
                ramPercentText.visible = false
                swapInfoText.visible = showSwap
                swapPercentText.visible = false
            }
            
            onExited: {
                ramInfoText.visible = false
                ramPercentText.visible = true
                swapInfoText.visible = false
                swapPercentText.visible = showSwap
            }
        }
    }
    
}
