// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
internal import NashiRuntime

// Documented members of FileManager that the vendored class does not declare
// outside Apple's framework build. Each page is
// https://developer.apple.com/documentation/foundation/filemanager/<member>.
extension FileManager {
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
