// Lê CPU, placa de vídeo e memória pelo ksystemstats (o mesmo do Monitor do Sistema).
import QtQuick
import org.kde.ksysguard.sensors as Sensors

QtObject {
    readonly property real cpu: cpuS.value === undefined ? NaN : cpuS.value
    readonly property real gpu: {
        const v = [gpuA.value, gpu1.value, gpu0.value].find(x => x !== undefined && x !== null && !isNaN(x))
        return v === undefined ? NaN : v
    }
    readonly property real ramUsada: ramU.value === undefined ? NaN : ramU.value / 1073741824
    readonly property real ramTotal: ramT.value === undefined ? NaN : ramT.value / 1073741824
    readonly property real temp: tmp.value === undefined ? NaN : tmp.value
    property int intervalo: 1500
    property list<QtObject> s: [
        Sensors.Sensor { id: cpuS; sensorId: "cpu/all/usage"; updateRateLimit: intervalo },
        Sensors.Sensor { id: gpuA; sensorId: "gpu/all/usage"; updateRateLimit: intervalo },
        Sensors.Sensor { id: gpu1; sensorId: "gpu/gpu1/usage"; updateRateLimit: intervalo },
        Sensors.Sensor { id: gpu0; sensorId: "gpu/gpu0/usage"; updateRateLimit: intervalo },
        Sensors.Sensor { id: ramU; sensorId: "memory/physical/used"; updateRateLimit: intervalo },
        Sensors.Sensor { id: ramT; sensorId: "memory/physical/total"; updateRateLimit: 60000 },
        Sensors.Sensor { id: tmp; sensorId: "cpu/all/averageTemperature"; updateRateLimit: intervalo }
    ]
}
