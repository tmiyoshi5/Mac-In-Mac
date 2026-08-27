import Foundation

#if arch(arm64)

public let vmBundlePath = NSHomeDirectory() + "/Mac-In-Mac/VM.bundle/"
public let vmBundleURL = URL(fileURLWithPath: vmBundlePath)

public let auxiliaryStorageURL = vmBundleURL.appendingPathComponent("AuxiliaryStorage")
public let diskImageURL = vmBundleURL.appendingPathComponent("Disk.img")
public let hardwareModelURL = vmBundleURL.appendingPathComponent("HardwareModel")
public let machineIdentifierURL = vmBundleURL.appendingPathComponent("MachineIdentifier")
public let restoreImageURL = vmBundleURL.appendingPathComponent("RestoreImage.ipsw")
public let saveFileURL = vmBundleURL.appendingPathComponent("SaveFile.vzvmsave")

#endif
