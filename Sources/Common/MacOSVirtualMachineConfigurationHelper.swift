import Foundation
import Virtualization

#if arch(arm64)

public struct MacOSVirtualMachineConfigurationHelper {
    private static let config = VMConfig.load()

    public static func computeCPUCount() -> Int {
        return config.resolvedCPUCount()
    }

    public static func computeMemorySize() -> UInt64 {
        return config.resolvedMemorySize()
    }

    public static func createBootLoader() -> VZMacOSBootLoader {
        return VZMacOSBootLoader()
    }

    public static func createBlockDeviceConfiguration() -> VZVirtioBlockDeviceConfiguration {
        guard let diskImageAttachment = try? VZDiskImageStorageDeviceAttachment(url: diskImageURL, readOnly: false) else {
            fatalError("Failed to create disk image.")
        }
        let disk = VZVirtioBlockDeviceConfiguration(attachment: diskImageAttachment)
        return disk
    }

    public static func createGraphicsDeviceConfiguration() -> VZMacGraphicsDeviceConfiguration {
        let graphicsConfiguration = VZMacGraphicsDeviceConfiguration()
        graphicsConfiguration.displays = [
            VZMacGraphicsDisplayConfiguration(
                widthInPixels: config.resolvedDisplayWidth(),
                heightInPixels: config.resolvedDisplayHeight(),
                pixelsPerInch: config.resolvedDisplayPPI()
            )
        ]
        return graphicsConfiguration
    }

    public static func createNetworkDeviceConfiguration() -> VZVirtioNetworkDeviceConfiguration {
        let networkDevice = VZVirtioNetworkDeviceConfiguration()
        networkDevice.attachment = VZNATNetworkDeviceAttachment()
        return networkDevice
    }

    public static func createSoundDeviceConfiguration() -> VZVirtioSoundDeviceConfiguration {
        let audioConfiguration = VZVirtioSoundDeviceConfiguration()

        let inputStream = VZVirtioSoundDeviceInputStreamConfiguration()
        inputStream.source = VZHostAudioInputStreamSource()

        let outputStream = VZVirtioSoundDeviceOutputStreamConfiguration()
        outputStream.sink = VZHostAudioOutputStreamSink()

        audioConfiguration.streams = [inputStream, outputStream]
        return audioConfiguration
    }

    public static func createPointingDeviceConfiguration() -> VZPointingDeviceConfiguration {
        return VZMacTrackpadConfiguration()
    }

    public static func createKeyboardConfiguration() -> VZKeyboardConfiguration {
        return VZMacKeyboardConfiguration()
    }

    public static func createSharedDirectoryConfiguration() -> VZVirtioFileSystemDeviceConfiguration {
        let sharedDir = vmBundleURL.deletingLastPathComponent().appendingPathComponent("Shared")
        try? FileManager.default.createDirectory(at: sharedDir, withIntermediateDirectories: true)
        let share = VZSingleDirectoryShare(directory: VZSharedDirectory(url: sharedDir, readOnly: false))
        let device = VZVirtioFileSystemDeviceConfiguration(tag: VZVirtioFileSystemDeviceConfiguration.macOSGuestAutomountTag)
        device.share = share
        return device
    }

}

#endif
