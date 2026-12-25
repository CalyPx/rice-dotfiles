import QtQuick
import org.kde.ksysguard.sensors as Sensors

// CPU load, CPU temperature and memory, read from KDE's own system monitor service.
Item {
    readonly property string line: {
        const p = [];
        if (cpu.value !== undefined) p.push("CPU " + Math.round(cpu.value) + "%");
        if (temp.value) p.push(Math.round(temp.value) + "°C");
        if (mem.value) p.push("RAM " + (mem.value / 1073741824).toFixed(1) + " GB");
        return p.join("   ");
    }
    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage"; updateRateLimit: 2000 }
    Sensors.Sensor { id: temp; sensorId: "cpu/all/averageTemperature"; updateRateLimit: 2000 }
    Sensors.Sensor { id: mem; sensorId: "memory/physical/used"; updateRateLimit: 2000 }
}
