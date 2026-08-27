import Foundation
import Virtualization

#if arch(arm64)

public struct VMConfig: Codable {
    public var cpuCount: Int?
    public var memoryGB: Int?
    public var diskSizeGB: Int?
    public var displayWidth: Int?
    public var displayHeight: Int?
    public var displayPPI: Int?

    public static let configURL = vmBundleURL.deletingLastPathComponent().appendingPathComponent("config.json")

    public static let `default` = VMConfig(
        cpuCount: nil,
        memoryGB: 4,
        diskSizeGB: 64,
        displayWidth: 1920,
        displayHeight: 1200,
        displayPPI: 80
    )

    public static func load() -> VMConfig {
        guard let data = try? Data(contentsOf: configURL),
              let config = try? JSONDecoder().decode(VMConfig.self, from: data) else {
            return .default
        }
        return config
    }

    public func resolvedCPUCount() -> Int {
        let totalAvailableCPUs = ProcessInfo.processInfo.processorCount

        var count: Int
        if let cpuCount = cpuCount {
            count = cpuCount
        } else {
            count = max(1, totalAvailableCPUs / 2)
        }
        count = max(count, VZVirtualMachineConfiguration.minimumAllowedCPUCount)
        count = min(count, VZVirtualMachineConfiguration.maximumAllowedCPUCount)
        return count
    }

    public func resolvedMemorySize() -> UInt64 {
        let gb = UInt64(memoryGB ?? 4)
        var size = gb * 1024 * 1024 * 1024
        size = max(size, VZVirtualMachineConfiguration.minimumAllowedMemorySize)
        size = min(size, VZVirtualMachineConfiguration.maximumAllowedMemorySize)
        return size
    }

    public func resolvedDiskSizeBytes() -> Int64 {
        let gb = Int64(diskSizeGB ?? 64)
        return gb * 1024 * 1024 * 1024
    }

    public func resolvedDisplayWidth() -> Int { displayWidth ?? 1920 }
    public func resolvedDisplayHeight() -> Int { displayHeight ?? 1200 }
    public func resolvedDisplayPPI() -> Int { displayPPI ?? 80 }
}

#endif
