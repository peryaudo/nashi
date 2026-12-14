// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
import Glibc
internal import NashiRuntime
import ObjectiveC

private func isSymbolicLink(_ url: URL) -> Bool {
    guard url.isFileURL else { return false }
    return url.withUnsafeFileSystemRepresentation { path in
        guard let path else { return false }
        var metadata = stat()
        return lstat(path, &metadata) == 0 && metadata.st_mode & S_IFMT == S_IFLNK
    }
}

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
        fileprivate var options = DirectoryEnumerationOptions(rawValue: 0)
        fileprivate var handler: ((URL, any Error) -> Bool)?
        private var pending: [Entry] = []
        private var current: Entry?
        private var shouldDescend = false
        private var started = false

        open var directoryAttributes: [FileAttributeKey: Any]? {
            guard !returnsURLs, let root else { return nil }
            return attributes(at: root)
        }

        open var fileAttributes: [FileAttributeKey: Any]? {
            guard !returnsURLs, let root, let current else { return nil }
            return attributes(at: root.appending(path: current.path))
        }

        private func attributes(at url: URL) -> [FileAttributeKey: Any]? {
            guard var attributes = try? manager.attributesOfItem(atPath: url.path) else { return nil }
            if let type = attributes[.type] as? String {
                attributes[.type] = type._bridgeToObjectiveC()
            }
            return attributes
        }

        open var level: Int { current?.depth ?? 0 }

        open func skipDescendents() { skipDescendants() }

        open func skipDescendants() { shouldDescend = false }

        open var isEnumeratingDirectoryPostOrder: Bool { current?.postOrder ?? false }

        open override func nextObject() -> Any? {
            guard let root else { return nil }
            if !started {
                started = true
                if returnsURLs && isSymbolicLink(root) {
                    _ = handler?(root, CocoaError(.fileReadUnknown, userInfo: [
                        NSFilePathErrorKey: root.path, NSURLErrorKey: root
                    ]))
                    return nil
                }
                if returnsURLs || (try? manager.attributesOfItem(atPath: root.path)[.type] as? String) == FileAttributeType.typeDirectory.rawValue {
                    appendChildren(of: "", at: 1, root: root)
                }
            } else if let current {
                if current.hint == .isDirectory && !current.postOrder && options.contains(.includesDirectoriesPostOrder) {
                    var post = current
                    post.postOrder = true
                    pending.append(post)
                }
                if shouldDescend {
                    shouldDescend = false
                    appendChildren(of: current.path, at: current.depth + 1, root: root)
                }
            }

            current = pending.popLast()
            guard let current else { return nil }
            let url = root.appending(path: current.path, directoryHint: current.hint)
            shouldDescend = current.hint == .isDirectory && !current.postOrder
                && !options.contains(.skipsSubdirectoryDescendants)
            if shouldDescend && options.contains(.skipsPackageDescendants) {
                shouldDescend = !url.isPackageDirectory
            }
            guard returnsURLs else { return current.path }
            if options.contains(.producesRelativePathURLs) {
                return URL(filePath: current.path, directoryHint: current.hint, relativeTo: root)
            }
            return url
        }

        private func appendChildren(of path: String, at depth: Int, root: URL) {
            let directory = path.isEmpty ? root : root.appending(path: path, directoryHint: .isDirectory)
            do {
                let entries = try manager.directoryEntries(at: directory, options: options, returnsURLs: returnsURLs)
                pending.append(contentsOf: entries.reversed().map { entry in
                    Entry(path: path.isEmpty ? entry.name : path + "/" + entry.name, depth: depth, hint: entry.hint)
                })
            } catch {
                if handler?(directory, error) == false { pending.removeAll() }
            }
        }
    }

    public func contentsOfDirectory(at url: URL, includingPropertiesForKeys keys: [URLResourceKey]?, options mask: DirectoryEnumerationOptions = DirectoryEnumerationOptions(rawValue: 0)) throws -> [URL] {
        try directoryEntries(at: url, options: mask, returnsURLs: true).map { entry in
            url.appending(component: entry.name, directoryHint: entry.hint)
        }
    }

    private func directoryEntries(at url: URL, options: DirectoryEnumerationOptions, returnsURLs: Bool) throws -> [(name: String, hint: URL.DirectoryHint)] {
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
            if options.contains(.skipsHiddenFiles) && name.hasPrefix(".") { return nil }
            let path = url.appending(component: name).path
            var metadata = stat()
            let fileType = lstat(path, &metadata) == 0 ? metadata.st_mode & S_IFMT : 0
            if returnsURLs && fileType == S_IFREG && name.hasPrefix("._") { return nil }
            return (name, fileType == S_IFDIR ? .isDirectory : .notDirectory)
        }
    }

    public func enumerator(at url: URL, includingPropertiesForKeys keys: [URLResourceKey]?, options mask: DirectoryEnumerationOptions = DirectoryEnumerationOptions(rawValue: 0), errorHandler handler: ((URL, any Error) -> Bool)? = nil) -> DirectoryEnumerator? {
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
        let root = URL(filePath: path, directoryHint: .isDirectory)
        enumerator.root = isSymbolicLink(root) ? root.resolvingSymlinksInPath() : root
        return enumerator
    }

    public func subpaths(atPath path: String) -> [String]? {
        try? subpathsOfDirectory(atPath: path)
    }

}

extension FileManager.DirectoryEnumerator: @unchecked Sendable {}

// https://developer.apple.com/documentation/foundation/urlresourcevalues/ispackage
public struct URLResourceValues {
    public var isPackage: Bool?
}

extension URL {
    // https://developer.apple.com/documentation/foundation/url/resourcevalues(forkeys:)
    public func resourceValues(forKeys keys: Set<URLResourceKey>) throws -> URLResourceValues {
        guard isFileURL, keys.contains(.isPackageKey) else { return URLResourceValues() }
        let attributes = try FileManager.default.attributesOfItem(atPath: path)
        let isDirectory = attributes[.type] as? String == FileAttributeType.typeDirectory.rawValue
        return URLResourceValues(isPackage: isDirectory && isPackageDirectory)
    }

    fileprivate var isPackageDirectory: Bool {
        // Oracle-observed extensions. See "Package classification" in docs/spec/Foundation/FileManager.md.
        switch pathExtension.lowercased() {
        case "app", "appex", "band", "bundle", "dext", "dist", "dsym", "fs",
             "gbproj", "imovielibrary", "kext", "key", "key-tef", "kth", "lpdf",
             "mdimporter", "menu", "mlpackage", "mpkg", "nmbtemplate", "numbers",
             "numbers-tef", "pages", "pages-tef", "photoslibrary", "pkg", "pkpass",
             "plugin", "ppp", "prefpane", "pvt", "qlgenerator", "rtfd", "saver",
             "scptd", "service", "slidesaver", "systemextension", "template",
             "theater", "wdgt", "webplugin", "xpc":
            return true
        default:
            return false
        }
    }
}

extension URLResourceKey: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString

    public func _bridgeToObjectiveC() -> NSString {
        rawValue._bridgeToObjectiveC()
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSString, result: inout URLResourceKey?) {
        result = _unconditionallyBridgeFromObjectiveC(source)
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSString, result: inout URLResourceKey?) -> Bool {
        _forceBridgeFromObjectiveC(source, result: &result)
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> URLResourceKey {
        URLResourceKey(rawValue: String._unconditionallyBridgeFromObjectiveC(source))
    }
}
