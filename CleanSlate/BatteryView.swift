import SwiftUI
import UIKit

final class BatteryModel: ObservableObject {
    @Published var level: Float = -1
    @Published var state: UIDevice.BatteryState = .unknown
    @Published var lowPower: Bool = false
    @Published var thermal: ProcessInfo.ThermalState = .nominal
    @Published var freeBytes: Int64 = 0
    @Published var totalBytes: Int64 = 0

    private var observers: [NSObjectProtocol] = []

    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        refresh()
        let c = NotificationCenter.default
        observers.append(c.addObserver(forName: UIDevice.batteryLevelDidChangeNotification, object: nil, queue: .main) { [weak self] _ in self?.refreshBattery() })
        observers.append(c.addObserver(forName: UIDevice.batteryStateDidChangeNotification, object: nil, queue: .main) { [weak self] _ in self?.refreshBattery() })
        observers.append(c.addObserver(forName: .NSProcessInfoPowerStateDidChange, object: nil, queue: .main) { [weak self] _ in self?.refresh() })
    }

    deinit {
        observers.forEach { NotificationCenter.default.removeObserver($0) }
    }

    func refresh() {
        refreshBattery()
        lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        thermal = ProcessInfo.processInfo.thermalState
        refreshStorage()
    }

    func refreshBattery() {
        level = UIDevice.current.batteryLevel
        state = UIDevice.current.batteryState
    }

    func refreshStorage() {
        let url = URL(fileURLWithPath: NSHomeDirectory())
        if let v = try? url.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey, .volumeTotalCapacityKey]) {
            freeBytes = Int64(v.volumeAvailableCapacityForImportantUsage ?? 0)
            totalBytes = Int64(v.volumeTotalCapacity ?? 0)
        }
    }

    var levelText: String {
        if level < 0 { return "Unknown" }
        return "\(Int(level * 100))%"
    }

    var stateText: String {
        switch state {
        case .charging: return "Charging"
        case .full: return "Full"
        case .unplugged: return "On battery"
        default: return "Unknown"
        }
    }

    var thermalText: String {
        switch thermal {
        case .nominal: return "Normal"
        case .fair: return "Warm"
        case .serious: return "Hot"
        case .critical: return "Very hot"
        @unknown default: return "Unknown"
        }
    }

    var freeText: String {
        ByteCountFormatter.string(fromByteCount: freeBytes, countStyle: .file)
    }

    var totalText: String {
        ByteCountFormatter.string(fromByteCount: totalBytes, countStyle: .file)
    }

    var freePercent: Double {
        guard totalBytes > 0 else { return 0 }
        return Double(freeBytes) / Double(totalBytes) * 100
    }
}

struct BatteryView: View {
    @StateObject private var model = BatteryModel()

    var body: some View {
        NavigationStack {
            List {
                Section("Live") {
                    row("Battery", model.levelText)
                    row("State", model.stateText)
                    row("Low Power Mode", model.lowPower ? "On" : "Off")
                    row("Temperature state", model.thermalText)
                }

                Section("Storage") {
                    row("Free", model.freeText)
                    row("Total", model.totalText)
                    row("Free %", String(format: "%.1f%%", model.freePercent))
                    if model.freePercent < 10 {
                        Text("Under 10% free space can make iOS feel slow. The phone needs room for cache and updates.")
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                }

                Section("What actually helps battery and smoothness") {
                    tip("Battery health", "Settings > Battery > Battery Health. Under 80% maximum capacity = replace the battery. No app can improve a worn battery.")
                    tip("Old update files", "Settings > General > iPhone Storage. If an iOS update is listed, tap it and Delete Update (can free several GB).")
                    tip("App caches", "iPhone Storage > big apps > Offload App (keeps data) or clear cache inside the app.")
                    tip("Reduce Motion", "Settings > Accessibility > Motion > Reduce Motion on.")
                    tip("Reduce Transparency", "Settings > Accessibility > Display & Text Size > Reduce Transparency on.")
                    tip("Background App Refresh", "Settings > General > Background App Refresh. Turn off for apps you don't need updating.")
                    tip("Charge limit", "Settings > Battery > Charging. 80% or 90% limit reduces battery wear.")
                    tip("Auto-Brightness", "Settings > Accessibility > Display & Text Size > Auto-Brightness on.")
                    Text("No app can change CPU speed, force brightness or block ads inside apps on stock iOS 18. Those are iOS limits, so CleanSlate does not fake them.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Battery")
            .toolbar {
                Button {
                    model.refresh()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).foregroundStyle(.secondary)
        }
    }

    private func tip(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline.bold())
            Text(body).font(.footnote).foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}
