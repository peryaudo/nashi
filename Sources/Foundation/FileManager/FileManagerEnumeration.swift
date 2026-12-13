// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
import Glibc
import ObjectiveC

extension FileManager {
    // https://developer.apple.com/documentation/foundation/filemanager/directoryenumerator
    open class DirectoryEnumerator: NSEnumerator {
        fileprivate struct Entry {
            let path: String
            let depth: Int
            let hint: URL.DirectoryHint
            var postOrder = false
        }

        fileprivate var manager = FileManager.default
        fileprivate var root: URL?
        fileprivate var returnsURLs = false
        fileprivate var options: DirectoryEnumerationOptions = []
        fileprivate var handler: ((URL, any Error) -> Bool)?
        private var pending: [Entry] = []
        private var current: Entry?
        private var shouldDescend = false
        private var started = false

        open var directoryAttributes: [FileAttributeKey: Any]? {
            guard !returnsURLs, let root else { return nil }
            return try? manager.attributesOfItem(atPath: root.path)
        }

        open var fileAttributes: [FileAttributeKey: Any]? {
            guard !returnsURLs, let root, let current else { return nil }
            return try? manager.attributesOfItem(atPath: root.appending(path: current.path).path)
        }

        open var level: Int { current?.depth ?? 0 }

        open func skipDescendents() { skipDescendants() }

        open func skipDescendants() { shouldDescend = false }

        open var isEnumeratingDirectoryPostOrder: Bool { current?.postOrder ?? false }

        open override func nextObject() -> Any? {
            guard let root else { return nil }
            if !started {
                started = true
                if returnsURLs || (try? manager.attributesOfItem(atPath: root.path)[.type] as? FileAttributeType) == .typeDirectory {
                    appendChildren(of: "", at: 1, root: root)
                }
            } else if shouldDescend, let current {
                shouldDescend = false
                if options.contains(.includesDirectoriesPostOrder) {
                    var post = current
                    post.postOrder = true
                    pending.append(post)
                }
                appendChildren(of: current.path, at: current.depth + 1, root: root)
            }

            current = pending.popLast()
            guard let current else { return nil }
            shouldDescend = current.hint == .isDirectory && !current.postOrder
                && !options.contains(.skipsSubdirectoryDescendants)
            guard returnsURLs else { return current.path }
            if options.contains(.producesRelativePathURLs) {
                return URL(filePath: current.path, directoryHint: current.hint, relativeTo: root)
            }
            return root.appending(path: current.path, directoryHint: current.hint)
        }

        private func appendChildren(of path: String, at depth: Int, root: URL) {
            let directory = path.isEmpty ? root : root.appending(path: path, directoryHint: .isDirectory)
            do {
                let entries = try manager.directoryEntries(at: directory, options: options, skipsAppleDoubleFiles: returnsURLs)
                pending.append(contentsOf: entries.reversed().map { entry in
                    Entry(path: path.isEmpty ? entry.name : path + "/" + entry.name, depth: depth, hint: entry.hint)
                })
            } catch {
                if handler?(directory, error) == false { pending.removeAll() }
            }
        }
    }

    public func contentsOfDirectory(at url: URL, includingPropertiesForKeys keys: [URLResourceKey]?, options mask: DirectoryEnumerationOptions = []) throws -> [URL] {
        try directoryEntries(at: url, options: mask, skipsAppleDoubleFiles: true).map { entry in
            url.appending(component: entry.name, directoryHint: entry.hint)
        }
    }

    private func directoryEntries(at url: URL, options: DirectoryEnumerationOptions, skipsAppleDoubleFiles: Bool) throws -> [(name: String, hint: URL.DirectoryHint)] {
        guard url.isFileURL else {
            throw CocoaError(.fileReadUnsupportedScheme, userInfo: [NSURLErrorKey: url])
        }
        let names: [String]
        do {
            names = try contentsOfDirectory(atPath: url.path)
        } catch {
            let underlying = (error as NSError).userInfo[NSUnderlyingErrorKey]
            var info: [String: Any] = [NSFilePathErrorKey: url.path, NSURLErrorKey: url]
            info[NSUnderlyingErrorKey] = underlying
            throw NSError(domain: NSCocoaErrorDomain, code: (error as NSError).code, userInfo: info)
        }
        return names.compactMap { name in
            if skipsAppleDoubleFiles && name.hasPrefix("._") { return nil }
            if options.contains(.skipsHiddenFiles) && name.hasPrefix(".") { return nil }
            let path = url.appending(component: name).path
            var metadata = stat()
            let directory = lstat(path, &metadata) == 0 && metadata.st_mode & S_IFMT == S_IFDIR
            return (name, directory ? .isDirectory : .notDirectory)
        }
    }

    public func enumerator(at url: URL, includingPropertiesForKeys keys: [URLResourceKey]?, options mask: DirectoryEnumerationOptions = [], errorHandler handler: ((URL, any Error) -> Bool)? = nil) -> DirectoryEnumerator? {
        let enumerator = DirectoryEnumerator()
        enumerator.manager = self
        enumerator.root = url
        enumerator.returnsURLs = true
        enumerator.options = mask
        enumerator.handler = handler
        return enumerator
    }

    public func enumerator(atPath path: String) -> DirectoryEnumerator? {
        guard fileExists(atPath: path) else { return nil }
        let enumerator = DirectoryEnumerator()
        enumerator.manager = self
        enumerator.root = URL(filePath: path, directoryHint: .isDirectory)
        return enumerator
    }

    public func subpaths(atPath path: String) -> [String]? {
        try? subpathsOfDirectory(atPath: path)
    }

    public func fileExists(atPath path: String, isDirectory: UnsafeMutablePointer<ObjCBool>?) -> Bool {
        var directory = false
        guard fileExists(atPath: path, isDirectory: &directory) else { return false }
        isDirectory?.pointee = ObjCBool(directory)
        return true
    }
}

extension FileManager.DirectoryEnumerator: @unchecked Sendable {}
