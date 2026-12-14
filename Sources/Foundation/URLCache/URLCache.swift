// SPDX-License-Identifier: Apache-2.0
// Simulator observations are recorded in docs/spec/Foundation/URLCache.md.

import ObjectiveC
import FoundationEssentials
internal import Synchronization
internal import NashiRuntime

@objc(NSURLCache)
open class URLCache: NSObject, @unchecked Sendable {
    private final class Entry: Sendable {
        let response: CachedURLResponse
        let size: Int

        init(response: CachedURLResponse) {
            self.response = response
            size = response.data.count
        }
    }

    private struct DirectoryEntry {
        let entry: Entry
        var isVisible = false
    }

    private struct State {
        var memoryCapacity: Int?
        var diskCapacity: Int?
        var directory: URL?
        var memoryUsage = 0
        var entries: [String: Entry] = [:]
    }

    // Disk initialization and assignment use different limits (O3).
    private static let minimumInitialDiskCapacity = 15_001
    private static let defaultDiskCapacity = 20 * 1024 * 1024
    private static let minimumAssignedDiskCapacity = 5 * 1024 * 1024
    private static let removalAccountingOverhead = 512

    private let state: Mutex<State>
    private static let directoryEntries = Mutex<[URL: [String: DirectoryEntry]]>([:])
    private static let sharedCache = Mutex(URLCache(memoryCapacity: 512_000,
                                                    diskCapacity: 10_000_000))

    open class var shared: URLCache {
        get { sharedCache.withLock { $0 } }
        set {
            let previous = sharedCache.withLock { cache in
                let previous = cache
                cache = newValue
                return previous
            }
            withExtendedLifetime(previous) {}
        }
    }

    internal init(inMemoryWithUnknownCapacities: Void) {
        state = Mutex(State(memoryCapacity: nil, diskCapacity: nil))
        super.init()
    }

    @available(iOS, introduced: 2.0, deprecated: 27.3)
    @available(macOS, introduced: 10.2, deprecated: 27.3)
    @available(tvOS, introduced: 9.0, deprecated: 27.3)
    @available(watchOS, introduced: 2.0, deprecated: 27.3)
    @available(visionOS, introduced: 1.0, deprecated: 27.3)
    public init(memoryCapacity: Int, diskCapacity: Int, diskPath path: String?) {
        let initialDiskCapacity: Int
        if diskCapacity == 0 || diskCapacity >= Self.minimumInitialDiskCapacity {
            initialDiskCapacity = diskCapacity
        } else {
            initialDiskCapacity = Self.defaultDiskCapacity
        }
        state = Mutex(State(memoryCapacity: memoryCapacity, diskCapacity: initialDiskCapacity))
        super.init()
    }

    @available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
    public convenience init(memoryCapacity: Int, diskCapacity: Int, directory: URL? = nil) {
        self.init(memoryCapacity: memoryCapacity, diskCapacity: diskCapacity, diskPath: directory?.path)
        let directory = directory?.standardizedFileURL
        state.withLock { $0.directory = directory }
    }

    private static func key(for request: URLRequest) -> String? {
        guard let url = request.url,
              var components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        else { return nil }
        components.percentEncodedHost = components.percentEncodedHost?.lowercased()
        return components.string
    }

    open func cachedResponse(for request: URLRequest) -> CachedURLResponse? {
        guard let key = Self.key(for: request) else { return nil }
        return state.withLock { state in
            if let local = state.entries[key] {
                if let directory = state.directory {
                    Self.publish(local, for: key, in: directory)
                }
                return local.response
            }
            guard let directory = state.directory, let diskCapacity = state.diskCapacity, diskCapacity > 0 else { return nil }
            return Self.directoryEntries.withLock {
                guard let shared = $0[directory]?[key], shared.isVisible else { return nil }
                return shared.entry.response
            }
        }
    }

    open func storeCachedResponse(_ cachedResponse: CachedURLResponse, for request: URLRequest) {
        let policy = cachedResponse.storagePolicy
        guard let key = Self.key(for: request), policy != .notAllowed else { return }
        let entry = Entry(response: cachedResponse)
        let previous = state.withLock { state -> (Entry?, Entry?) in
            guard let capacity = state.memoryCapacity else {
                nashiUnimplemented("URLCache.memoryCapacity")
            }
            guard entry.size < capacity else { return (nil, nil) }
            let oldSize = state.entries[key]?.size ?? 0
            let (usage, overflow) = (state.memoryUsage - oldSize).addingReportingOverflow(entry.size)
            guard !overflow, usage <= capacity else { return (nil, nil) }
            state.memoryUsage = usage
            let local = state.entries.updateValue(entry, forKey: key)
            if let directory = state.directory, let diskCapacity = state.diskCapacity,
               policy == .allowed, entry.size < diskCapacity {
                let shared = Self.directoryEntries.withLock {
                    $0[directory, default: [:]].updateValue(DirectoryEntry(entry: entry), forKey: key)
                }
                // O16 observes visibility after the writer's lookup or a run-loop turn.
                RunLoop.current.perform { [weak entry] in
                    guard let entry else { return }
                    Self.publish(entry, for: key, in: directory)
                }
                return (local, shared?.entry)
            }
            return (local, Self.removeDirectoryEntry(for: key, in: state.directory))
        }
        withExtendedLifetime(previous) {}
    }

    private static func publish(_ entry: Entry, for key: String, in directory: URL) {
        directoryEntries.withLock { directories in
            guard directories[directory]?[key]?.entry === entry else { return }
            directories[directory]?[key]?.isVisible = true
        }
    }

    private static func removeDirectoryEntry(for key: String, in directory: URL?) -> Entry? {
        guard let directory else { return nil }
        return directoryEntries.withLock { directories in
            let removed = directories[directory]?.removeValue(forKey: key)
            if directories[directory]?.isEmpty == true {
                directories.removeValue(forKey: directory)
            }
            return removed?.entry
        }
    }

    open func removeCachedResponse(for request: URLRequest) {
        guard let key = Self.key(for: request) else { return }
        let removed = state.withLock { state -> (Entry?, Entry?) in
            let shared = Self.removeDirectoryEntry(for: key, in: state.directory)
            guard let entry = state.entries.removeValue(forKey: key) else { return (nil, shared) }
            // Individual removal debits the payload and a fixed overhead (O12).
            state.memoryUsage -= entry.size
            state.memoryUsage -= Self.removalAccountingOverhead
            return (entry, shared)
        }
        withExtendedLifetime(removed) {}
    }

    @available(iOS 8.0, macOS 10.10, *)
    open func removeCachedResponses(since date: Date) {
        // docs/spec/Foundation/URLCache.md (O14): date removal leaves direct memory entries in place.
    }

    open func removeAllCachedResponses() {
        let removed = state.withLock { state in
            let entries = state.entries
            state.entries = [:]
            state.memoryUsage = 0
            let shared = state.directory.flatMap { directory in
                Self.directoryEntries.withLock { $0.removeValue(forKey: directory) }
            }
            return (entries, shared)
        }
        withExtendedLifetime(removed) {}
    }

    open var currentDiskUsage: Int {
        // docs/spec/Foundation/URLCache.md (O5): direct stores use memory and leave disk usage zero.
        0
    }

    open var diskCapacity: Int {
        get {
            state.withLock {
                guard let capacity = $0.diskCapacity else {
                    nashiUnimplemented("URLCache.diskCapacity")
                }
                return capacity
            }
        }
        set {
            guard newValue == 0 || newValue >= Self.minimumAssignedDiskCapacity else { return }
            state.withLock { $0.diskCapacity = newValue }
        }
    }

    open var currentMemoryUsage: Int { state.withLock { $0.memoryUsage } }

    open var memoryCapacity: Int {
        get {
            state.withLock {
                guard let capacity = $0.memoryCapacity else {
                    nashiUnimplemented("URLCache.memoryCapacity")
                }
                return capacity
            }
        }
        set { state.withLock { $0.memoryCapacity = newValue } }
    }
}

extension URLCache {
    public typealias StoragePolicy = NSURLCacheStoragePolicy
}

@objc(NSCachedURLResponse)
open class CachedURLResponse: NSObject, NSSecureCoding, NSCopying, @unchecked Sendable {
    private let storedResponse: URLResponse
    private let storedData: Data
    private let storedUserInfo: [AnyHashable: Any]?
    private let storedPolicy: URLCache.StoragePolicy

    public init(response: URLResponse, data: Data) {
        storedResponse = response
        storedData = data
        storedUserInfo = nil
        storedPolicy = .allowed
        super.init()
    }

    public init(response: URLResponse, data: Data, userInfo: [AnyHashable: Any]? = nil,
                storagePolicy: URLCache.StoragePolicy) {
        storedResponse = response
        storedData = data
        storedUserInfo = userInfo
        storedPolicy = storagePolicy
        super.init()
    }

    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding,
              let response = coder.decodeObject(of: URLResponse.self, forKey: "response"),
              let data = coder.decodeObject(of: NSData.self, forKey: "data"),
              let policy = URLCache.StoragePolicy(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "policy")))
        else { return nil }
        storedResponse = response
        storedData = data as Data
        storedPolicy = policy
        storedUserInfo = coder.decodePropertyList(forKey: "userInfo") as? [AnyHashable: Any]
        super.init()
    }

    open class var supportsSecureCoding: Bool {
        URLResponse.supportsSecureCoding && NSData.supportsSecureCoding
    }

    open func encode(with coder: NSCoder) {
        coder.encode(storedResponse, forKey: "response")
        coder.encode(storedData as NSData, forKey: "data")
        coder.encode(Int(bitPattern: storedPolicy.rawValue), forKey: "policy")
        coder.encode(storedUserInfo, forKey: "userInfo")
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open var response: URLResponse { storedResponse }
    open var data: Data { storedData }
    open var userInfo: [AnyHashable: Any]? { storedUserInfo }
    open var storagePolicy: URLCache.StoragePolicy { storedPolicy }
}
