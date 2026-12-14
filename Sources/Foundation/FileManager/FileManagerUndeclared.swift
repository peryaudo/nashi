// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
import ObjectiveC
internal import NashiRuntime

// Documented members of FileManager that the vendored class does not declare
// outside Apple's framework build. Each page is
// https://developer.apple.com/documentation/foundation/filemanager/<member>.
extension FileManager {
    public struct VolumeEnumerationOptions {
        @usableFromInline
        internal static var empty: Self { Self() }
    }

    @available(iOS 26.0, *)
    public struct UbiquityIdentityDidChangeMessage {}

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
        options: VolumeEnumerationOptions = .empty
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
        nashiUnimplemented("FileManager.containerURL(forSecurityApplicationGroupIdentifier:)")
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
