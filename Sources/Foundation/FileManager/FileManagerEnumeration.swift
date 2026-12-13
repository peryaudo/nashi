// SPDX-License-Identifier: Apache-2.0
// The members of the area Foundation/FileManager that the exported `FileManager` of swift-foundation
// does not declare outside Apple's framework build (docs/spec/Foundation/FileManager.md,
// "What Nashi declares"). Declared from the pages under
// https://developer.apple.com/documentation/foundation/filemanager.

import FoundationEssentials
import ObjectiveC
internal import NashiRuntime

extension FileManager {
    // https://developer.apple.com/documentation/foundation/filemanager/directoryenumerator
    open class DirectoryEnumerator: NSEnumerator {
        open var directoryAttributes: [FileAttributeKey: Any]? {
            nashiUnimplemented("FileManager.DirectoryEnumerator.directoryAttributes")
        }

        open var fileAttributes: [FileAttributeKey: Any]? {
            nashiUnimplemented("FileManager.DirectoryEnumerator.fileAttributes")
        }

        open var level: Int {
            nashiUnimplemented("FileManager.DirectoryEnumerator.level")
        }

        open func skipDescendents() {
            nashiUnimplemented("FileManager.DirectoryEnumerator.skipDescendents()")
        }

        open func skipDescendants() {
            nashiUnimplemented("FileManager.DirectoryEnumerator.skipDescendants()")
        }

        open var isEnumeratingDirectoryPostOrder: Bool {
            nashiUnimplemented("FileManager.DirectoryEnumerator.isEnumeratingDirectoryPostOrder")
        }
    }

    public func contentsOfDirectory(at url: URL, includingPropertiesForKeys keys: [URLResourceKey]?, options mask: FileManager.DirectoryEnumerationOptions = []) throws -> [URL] {
        nashiUnimplemented("FileManager.contentsOfDirectory(at:includingPropertiesForKeys:options:)")
    }

    public func enumerator(at url: URL, includingPropertiesForKeys keys: [URLResourceKey]?, options mask: FileManager.DirectoryEnumerationOptions = [], errorHandler handler: ((URL, any Error) -> Bool)? = nil) -> FileManager.DirectoryEnumerator? {
        nashiUnimplemented("FileManager.enumerator(at:includingPropertiesForKeys:options:errorHandler:)")
    }

    public func enumerator(atPath path: String) -> FileManager.DirectoryEnumerator? {
        nashiUnimplemented("FileManager.enumerator(atPath:)")
    }

    public func subpaths(atPath path: String) -> [String]? {
        nashiUnimplemented("FileManager.subpaths(atPath:)")
    }

    public func fileExists(atPath path: String, isDirectory: UnsafeMutablePointer<ObjCBool>?) -> Bool {
        nashiUnimplemented("FileManager.fileExists(atPath:isDirectory:)")
    }
}

extension FileManager.DirectoryEnumerator: @unchecked Sendable {}
