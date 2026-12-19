// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
import ObjectiveC
internal import NashiRuntime

// Documented members of FileManager that the vendored class does not declare
// outside Apple's framework build. Each page is
// https://developer.apple.com/documentation/foundation/filemanager/<member>.
extension FileManager {
    // https://developer.apple.com/documentation/foundation/filemanager/volumeenumerationoptions
    @frozen
    public struct VolumeEnumerationOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }

        public static let skipHiddenVolumes = Self(rawValue: 1 << 1)
        public static let produceFileReferenceURLs = Self(rawValue: 1 << 2)
    }

    // https://developer.apple.com/documentation/foundation/filemanager/ubiquityidentitydidchangemessage
    @available(iOS 26.0, *)
    public struct UbiquityIdentityDidChangeMessage: Sendable {
        public init() {}
    }

    public var ubiquityIdentityToken: (any NSCoding & NSCopying & NSObjectProtocol)? {
        nashiUnimplemented("FileManager.ubiquityIdentityToken")
    }

    @available(iOS 26.0, *)
    public func fetchLatestRemoteVersionOfItem(
        at url: URL,
        completionHandler: @escaping @Sendable (NSFileVersion?, (any Error)?) -> Void
    ) {
        nashiUnimplemented("FileManager.fetchLatestRemoteVersionOfItem(at:completionHandler:)")
    }

    public func mountedVolumeURLs(
        includingResourceValuesForKeys propertyKeys: [URLResourceKey]?,
        options: FileManager.VolumeEnumerationOptions = []
    ) -> [URL]? {
        nashiUnimplemented("FileManager.mountedVolumeURLs(includingResourceValuesForKeys:options:)")
    }

    @available(iOS 26.0, *)
    public func pauseSyncForUbiquitousItem(
        at url: URL,
        completionHandler: @escaping @Sendable ((any Error)?) -> Void
    ) {
        nashiUnimplemented("FileManager.pauseSyncForUbiquitousItem(at:completionHandler:)")
    }

    public func replaceItem(
        at originalItemURL: URL,
        withItemAt newItemURL: URL,
        backupItemName: String?,
        options: ItemReplacementOptions = [],
        resultingItemURL resultingURL: AutoreleasingUnsafeMutablePointer<NSURL?>?
    ) throws {
        nashiUnimplemented("FileManager.replaceItem(at:withItemAt:backupItemName:options:resultingItemURL:)")
    }

    @available(iOS 11.0, *)
    public func getFileProviderServicesForItem(
        at url: URL,
        completionHandler: @escaping @Sendable ([NSFileProviderServiceName: NSFileProviderService]?, (any Error)?) -> Void
    ) {
        nashiUnimplemented("FileManager.getFileProviderServicesForItem(at:completionHandler:)")
    }

    @available(iOS 26.0, *)
    public func resumeSyncForUbiquitousItem(
        at url: URL,
        with behavior: NSFileManagerResumeSyncBehavior,
        completionHandler: @escaping @Sendable ((any Error)?) -> Void
    ) {
        nashiUnimplemented("FileManager.resumeSyncForUbiquitousItem(at:with:completionHandler:)")
    }

    @available(iOS 26.0, *)
    public func uploadLocalVersionOfUbiquitousItem(
        at url: URL,
        withConflictResolutionPolicy conflictResolutionPolicy: NSFileManagerUploadLocalVersionConflictPolicy,
        completionHandler: @escaping @Sendable (NSFileVersion?, (any Error)?) -> Void
    ) {
        nashiUnimplemented(
            "FileManager.uploadLocalVersionOfUbiquitousItem(at:withConflictResolutionPolicy:completionHandler:)"
        )
    }

    public func trashItem(at url: URL, resultingItemURL: AutoreleasingUnsafeMutablePointer<NSURL?>?) throws {
        nashiUnimplemented("FileManager.trashItem(at:resultingItemURL:)")
    }

    public func url(
        forPublishingUbiquitousItemAt url: URL,
        expiration outDate: AutoreleasingUnsafeMutablePointer<NSDate?>?
    ) throws -> URL {
        nashiUnimplemented("FileManager.url(forPublishingUbiquitousItemAt:expiration:)")
    }

    public func componentsToDisplay(forPath path: String) -> [String]? {
        nashiUnimplemented("FileManager.componentsToDisplay(forPath:)")
    }

    public func containerURL(forSecurityApplicationGroupIdentifier groupIdentifier: String) -> URL? {
        // docs/spec/Foundation/SandboxDirectories.md U14 records nil for unentitled apps.
        return nil
    }

    public func displayName(atPath path: String) -> String {
        nashiUnimplemented("FileManager.displayName(atPath:)")
    }

    public func evictUbiquitousItem(at url: URL) throws {
        nashiUnimplemented("FileManager.evictUbiquitousItem(at:)")
    }

    public func fileSystemRepresentation(withPath path: String) -> UnsafePointer<CChar> {
        nashiUnimplemented("FileManager.fileSystemRepresentation(withPath:)")
    }

    public func getRelationship(
        _ outRelationship: UnsafeMutablePointer<FileManager.URLRelationship>,
        of directory: FileManager.SearchPathDirectory,
        in domainMask: FileManager.SearchPathDomainMask,
        toItemAt url: URL
    ) throws {
        nashiUnimplemented("FileManager.getRelationship(_:of:in:toItemAt:)")
    }

    public func getRelationship(
        _ outRelationship: UnsafeMutablePointer<FileManager.URLRelationship>,
        ofDirectoryAt directoryURL: URL,
        toItemAt otherURL: URL
    ) throws {
        nashiUnimplemented("FileManager.getRelationship(_:ofDirectoryAt:toItemAt:)")
    }

    public func isUbiquitousItem(at url: URL) -> Bool {
        nashiUnimplemented("FileManager.isUbiquitousItem(at:)")
    }

    public func replaceItemAt(
        _ originalItemURL: URL,
        withItemAt newItemURL: URL,
        backupItemName: String? = nil,
        options: FileManager.ItemReplacementOptions = []
    ) throws -> URL? {
        nashiUnimplemented("FileManager.replaceItemAt(_:withItemAt:backupItemName:options:)")
    }

    public func setUbiquitous(_ flag: Bool, itemAt url: URL, destinationURL: URL) throws {
        nashiUnimplemented("FileManager.setUbiquitous(_:itemAt:destinationURL:)")
    }

    public func startDownloadingUbiquitousItem(at url: URL) throws {
        nashiUnimplemented("FileManager.startDownloadingUbiquitousItem(at:)")
    }

    public func url(forUbiquityContainerIdentifier containerIdentifier: String?) -> URL? {
        nashiUnimplemented("FileManager.url(forUbiquityContainerIdentifier:)")
    }
}

// https://developer.apple.com/documentation/foundation/nsfileversion
@objc(NSFileVersion)
public class NSFileVersion: NSObject {
    private init(unavailable: Void) {
        nashiUnimplemented("NSFileVersion.init")
    }
}

// https://developer.apple.com/documentation/foundation/nsfilemanagerresumesyncbehavior
@available(iOS 26.0, *)
@frozen
public struct NSFileManagerResumeSyncBehavior: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public static let preserveLocalChanges = Self(value: 0)
    public static let afterUploadWithFailOnConflict = Self(value: 1)
    public static let dropLocalChanges = Self(value: 2)

    public let rawValue: Int

    public init?(rawValue: Int) {
        self.rawValue = rawValue
    }

    private init(value: Int) {
        rawValue = value
    }
}

// https://developer.apple.com/documentation/foundation/nsfilemanageruploadlocalversionconflictpolicy
@available(iOS 26.0, *)
@frozen
public struct NSFileManagerUploadLocalVersionConflictPolicy: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public static let conflictPolicyDefault = Self(value: 0)
    public static let conflictPolicyFailOnConflict = Self(value: 1)

    public let rawValue: Int

    public init?(rawValue: Int) {
        self.rawValue = rawValue
    }

    private init(value: Int) {
        rawValue = value
    }
}

// https://developer.apple.com/documentation/foundation/nsfileproviderservicename
public struct NSFileProviderServiceName: RawRepresentable, Hashable, Sendable {
    public let rawValue: String

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

// https://developer.apple.com/documentation/foundation/nsfileproviderservice
@available(iOS 11.0, *)
@objc(NSFileProviderService)
public class NSFileProviderService: NSObject {
    private init(unavailable: Void) {
        nashiUnimplemented("NSFileProviderService.init")
    }

    public var name: NSFileProviderServiceName {
        nashiUnimplemented("NSFileProviderService.name")
    }

    // https://developer.apple.com/documentation/foundation/nsfileproviderservice/getfileproviderconnection(completionhandler:)
    public func getFileProviderConnection(
        completionHandler: @escaping @Sendable (NSXPCConnection?, (any Error)?) -> Void
    ) {
        nashiUnimplemented("NSFileProviderService.getFileProviderConnection(completionHandler:)")
    }
}
