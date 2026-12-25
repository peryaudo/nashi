// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/AppStorage.md.

import Foundation
internal import NashiRuntime

/// How one value type is read from and written to a key of a store.
@usableFromInline internal struct AppStorageCodec<Value> {
    /// `stored` is what a change is told by; `value` is nil where the property gives its default.
    let read: (UserDefaults, String) -> (stored: AnyHashable?, value: Value?)
    let write: (Value, UserDefaults, String) -> Void
}

private extension AppStorageCodec {
    static func typed(_ get: @escaping (UserDefaults, String) -> Value?,
                      _ set: @escaping (Value, UserDefaults, String) -> Void,
                      stored: @escaping (Value) -> AnyHashable) -> Self {
        Self(read: {
            let value = get($0, $1)
            return (value.map(stored), value)
        }, write: set)
    }

    var optional: AppStorageCodec<Value?> {
        AppStorageCodec<Value?>(read: {
            let result = read($0, $1)
            return (result.stored, result.value.map { .some($0) })
        }, write: { value, store, key in
            if let value { write(value, store, key) } else { store.removeObject(forKey: key) }
        })
    }

    func raw<R: RawRepresentable>(_: R.Type) -> AppStorageCodec<R> where R.RawValue == Value {
        AppStorageCodec<R>(read: {
            let result = read($0, $1)
            return (result.stored, result.value.flatMap { R(rawValue: $0) })
        }, write: { write($0.rawValue, $1, $2) })
    }
}

// A NaN is not equal to itself, which would make every notification a change.
private func comparable(_ number: Double) -> AnyHashable {
    number.isNaN ? AnyHashable("NaN") : AnyHashable(number)
}

// The typed getters answer false or zero for an absent key, so presence is asked first.
private extension AppStorageCodec where Value == Bool {
    static var bool: Self {
        typed({ $0.object(forKey: $1) == nil ? nil : $0.bool(forKey: $1) },
              { $1.set($0, forKey: $2) }, stored: { $0 })
    }
}

private extension AppStorageCodec where Value == Int {
    static var integer: Self {
        typed({ $0.object(forKey: $1) == nil ? nil : $0.integer(forKey: $1) },
              { $1.set($0, forKey: $2) }, stored: { $0 })
    }
}

private extension AppStorageCodec where Value == Double {
    static var double: Self {
        typed({ $0.object(forKey: $1) == nil ? nil : $0.double(forKey: $1) },
              { $1.set($0, forKey: $2) }, stored: { comparable($0) })
    }
}

private extension AppStorageCodec where Value == String {
    static var string: Self {
        typed({ $0.string(forKey: $1) }, { $1.set($0, forKey: $2) }, stored: { $0 })
    }
}

private extension AppStorageCodec where Value == URL {
    static var url: Self {
        typed({ $0.url(forKey: $1) }, { $1.set($0, forKey: $2) }, stored: { $0 })
    }
}

private extension AppStorageCodec where Value == Data {
    static var data: Self {
        typed({ $0.data(forKey: $1) }, { $1.set($0, forKey: $2) }, stored: { $0 })
    }
}

private extension AppStorageCodec where Value == Date {
    static var date: Self {
        typed({ $0.object(forKey: $1) as? Date }, { $1.set($0, forKey: $2) },
              stored: { comparable($0.timeIntervalSinceReferenceDate) })
    }
}

@_silgen_name("_NashiUserDefaultsWritesSameSuite")
private func userDefaultsWritesSameSuite(_ first: UserDefaults, _ second: UserDefaults) -> Bool

/// Posts, under the key's name, what key-value observing of a store object would report.
@_silgen_name("_NashiUserDefaultsKeyChanges")
private func userDefaultsKeyChanges() -> NotificationCenter

/// The store objects that a property has ever been given. A change posted by one of them is heard by every
/// property of its suite whose key has no dot (memo, "Changes from elsewhere").
private final class GivenStores: @unchecked Sendable {
    static let shared = GivenStores()

    private struct Entry { weak var store: UserDefaults? }
    private let lock = NSLock()
    private var entries: [ObjectIdentifier: Entry] = [:]
    private var sweepAt = 16

    func add(_ store: UserDefaults) {
        lock.withLock {
            // An app may make a store for every view value, so the released ones are dropped.
            if entries.count >= sweepAt {
                entries = entries.filter { $0.value.store != nil }
                sweepAt = max(16, entries.count * 2)
            }
            entries[ObjectIdentifier(store)] = Entry(store: store)
        }
    }

    func contains(_ store: UserDefaults) -> Bool {
        lock.withLock { entries[ObjectIdentifier(store)]?.store === store }
    }
}

/// The mounted side of a property: the store and key it follows, and the views that read it.
@usableFromInline internal final class AppStorageLocation<Value>: @unchecked Sendable {
    let store: UserDefaults
    let key: String
    private let codec: AppStorageCodec<Value>
    private let lock = NSLock()
    private var stored: AnyHashable?
    private var value: Value?
    // A change was heard and `value` is not read again yet.
    private var stale = false
    private var readers: [ObjectIdentifier: WeakNode] = [:]
    private var observers: [(center: NotificationCenter, token: NSObjectProtocol)] = []

    init(store: UserDefaults, key: String, codec: AppStorageCodec<Value>) {
        self.store = store
        self.key = key
        self.codec = codec
        (stored, value) = codec.read(store, key)
        // A dot makes the key a key path and a leading "@" a collection operator, so neither is observed by key.
        // A key that starts with "@" and has no dot is never heard of (memo, "Changes from elsewhere").
        if key.contains(".") {
            observe(NotificationCenter.default, UserDefaults.didChangeNotification, observedByKey: false)
        } else if !key.hasPrefix("@") {
            observe(userDefaultsKeyChanges(), Notification.Name(key), observedByKey: true)
            observe(NotificationCenter.default, UserDefaults.didChangeNotification, observedByKey: false)
        }
    }

    private func observe(_ center: NotificationCenter, _ name: Notification.Name, observedByKey: Bool) {
        let token = center.addObserver(forName: name, object: nil, queue: nil) { [weak self] notification in
            self?.storeChanged(by: notification.object as? UserDefaults, observedByKey: observedByKey)
        }
        observers.append((center, token))
    }

    deinit { stop() }

    func stop() {
        for observer in observers { observer.center.removeObserver(observer.token) }
        observers = []
    }

    private func storeChanged(by poster: UserDefaults?, observedByKey: Bool) {
        guard let poster else { return }
        // A dotted key is heard through the property's own store object only.
        if key.contains(".") {
            guard poster === store else { return }
        } else {
            guard observedByKey || GivenStores.shared.contains(poster),
                  userDefaultsWritesSameSuite(poster, store) else { return }
        }
        let next = codec.read(store, key).stored
        let targets: [ViewNode] = lock.withLock {
            // A dotted key is told of every change its store posts, equal or not.
            guard next != stored || key.contains(".") else { return [] }
            stored = next
            stale = true
            readers = readers.filter { $0.value.value != nil }
            // What an action reads changes with the next turn of the main run loop, not at once.
            RunLoop.main.perform { [weak self] in self?.reload() }
            return readers.values.compactMap { $0.value }
        }
        // A setting's change carries no transaction, and no property is at the empty path.
        for reader in targets { reader.deliverExternalChange(at: []) }
    }

    private func reload() {
        let next = codec.read(store, key).value
        lock.withLock {
            value = next
            stale = false
        }
    }

    var current: Value? { lock.withLock { value } }

    func read() -> Value? {
        guard let reader = EvaluationContext.node else { return current }
        // An evaluation for another reason shows the last value heard of, not what the store holds now.
        if lock.withLock({ stale }) { reload() }
        return lock.withLock {
            readers[ObjectIdentifier(reader)] = WeakNode(reader)
            if let owner = EvaluationContext.readingDeferredOwner {
                readers[ObjectIdentifier(owner)] = WeakNode(owner)
            }
            return value
        }
    }

    func write(_ next: Value) {
        codec.write(next, store, key)
        reload()
    }
}

/// What was last written through a property that is not mounted, which it gives from then on.
@usableFromInline internal final class UnmountedValue<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var written: Value?

    var last: Value? {
        get { lock.withLock { written } }
        set { lock.withLock { written = newValue } }
    }
}

private enum DefaultAppStorageKey: EnvironmentKey {
    static var defaultValue: UserDefaults? { nil }
}

private extension EnvironmentValues {
    var nashiDefaultAppStorage: UserDefaults? {
        get { self[DefaultAppStorageKey.self] }
        set { self[DefaultAppStorageKey.self] = newValue }
    }
}

@frozen @propertyWrapper public struct AppStorage<Value>: DynamicProperty {
    private let key: String
    private let defaultValue: Value
    private let argument: UserDefaults?
    private let codec: AppStorageCodec<Value>
    private var location: AppStorageLocation<Value>?
    private let unmounted: UnmountedValue<Value>

    private init(_ defaultValue: Value, _ key: String, _ argument: UserDefaults?, _ codec: AppStorageCodec<Value>) {
        self.defaultValue = defaultValue
        self.key = key
        self.argument = argument
        self.codec = codec
        unmounted = UnmountedValue<Value>()
    }

    // A property that is not mounted goes to its own store, or else the standard one.
    private var unmountedStore: UserDefaults { argument ?? .standard }

    public var wrappedValue: Value {
        get {
            if let location { return location.read() ?? defaultValue }
            return unmounted.last ?? codec.read(unmountedStore, key).value ?? defaultValue
        }
        nonmutating set {
            if let location {
                location.write(newValue)
            } else {
                codec.write(newValue, unmountedStore, key)
                unmounted.last = newValue
            }
        }
    }

    public var projectedValue: Binding<Value> {
        let initial = location.map { $0.current ?? defaultValue } ?? wrappedValue
        return Binding(read: { wrappedValue }, write: { wrappedValue = $0 }, initial: initial,
                       location: BindingLocation(root: location ?? BindingIdentity()))
    }
}

extension AppStorage: @unchecked Sendable where Value: Sendable {}

extension AppStorage: MountProperty {
    // A parent's evaluation reaches the property's view every time.
    internal func sameInput(as other: Any) -> Bool { false }

    @MainActor internal mutating func mount(on node: ViewNode, slot: [Int], environment: EnvironmentValues,
                                            inputChanged: Bool) {
        let store = argument ?? environment.nashiDefaultAppStorage ?? .standard
        let existing = node.externalProperties[slot] as? AppStorageLocation<Value>
        if let existing, existing.store === store, existing.key == key {
            location = existing
            return
        }
        existing?.stop()
        GivenStores.shared.add(store)
        let mounted = AppStorageLocation(store: store, key: key, codec: codec)
        location = mounted
        node.externalProperties[slot] = mounted
        // A new key or store evaluates the view a second time. A scene or app node keeps no previous view and
        // gets none: the app's body, evaluated again, would make another store and never come to rest.
        if existing != nil && node.previous != nil {
            node.needsInstallationRefresh = true
            node.dirty = true
        }
    }
}

extension AppStorage {
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == Bool {
        self.init(wrappedValue, key, store, .bool)
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == Int {
        self.init(wrappedValue, key, store, .integer)
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == Double {
        self.init(wrappedValue, key, store, .double)
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == String {
        self.init(wrappedValue, key, store, .string)
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == URL {
        self.init(wrappedValue, key, store, .url)
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == Data {
        self.init(wrappedValue, key, store, .data)
    }
    @available(iOS 18.0, *)
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == Date {
        self.init(wrappedValue, key, store, .date)
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value: RawRepresentable, Value.RawValue == Int {
        self.init(wrappedValue, key, store, AppStorageCodec<Int>.integer.raw(Value.self))
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value: RawRepresentable, Value.RawValue == String {
        self.init(wrappedValue, key, store, AppStorageCodec<String>.string.raw(Value.self))
    }
}

extension AppStorage where Value: ExpressibleByNilLiteral {
    public init(_ key: String, store: UserDefaults? = nil) where Value == Bool? {
        self.init(nil, key, store, AppStorageCodec<Bool>.bool.optional)
    }
    public init(_ key: String, store: UserDefaults? = nil) where Value == Int? {
        self.init(nil, key, store, AppStorageCodec<Int>.integer.optional)
    }
    public init(_ key: String, store: UserDefaults? = nil) where Value == Double? {
        self.init(nil, key, store, AppStorageCodec<Double>.double.optional)
    }
    public init(_ key: String, store: UserDefaults? = nil) where Value == String? {
        self.init(nil, key, store, AppStorageCodec<String>.string.optional)
    }
    public init(_ key: String, store: UserDefaults? = nil) where Value == URL? {
        self.init(nil, key, store, AppStorageCodec<URL>.url.optional)
    }
    public init(_ key: String, store: UserDefaults? = nil) where Value == Data? {
        self.init(nil, key, store, AppStorageCodec<Data>.data.optional)
    }
    @available(iOS 18.0, *)
    public init(_ key: String, store: UserDefaults? = nil) where Value == Date? {
        self.init(nil, key, store, AppStorageCodec<Date>.date.optional)
    }
    @available(iOS 15.0, *)
    public init<R>(_ key: String, store: UserDefaults? = nil) where Value == R?, R: RawRepresentable, R.RawValue == Int {
        self.init(nil, key, store, AppStorageCodec<Int>.integer.raw(R.self).optional)
    }
    @available(iOS 15.0, *)
    public init<R>(_ key: String, store: UserDefaults? = nil) where Value == R?, R: RawRepresentable, R.RawValue == String {
        self.init(nil, key, store, AppStorageCodec<String>.string.raw(R.self).optional)
    }
}

public extension View {
    nonisolated func defaultAppStorage(_ store: UserDefaults) -> some View {
        EnvironmentValueView(content: self, keyPath: \EnvironmentValues.nashiDefaultAppStorage, value: store)
    }
}

private nonisolated struct AppStorageScene<Content: Scene>: Scene, LaunchScene {
    let content: Content
    let store: UserDefaults
    var body: Never { nashiUnimplemented("PrimitiveScene.body") }
    @MainActor func firstContent(in evaluation: SceneEvaluation, node: ViewNode) -> (any View)? {
        var environment = evaluation.environment
        environment.nashiDefaultAppStorage = store
        let inner = SceneEvaluation(engine: evaluation.engine, environment: environment)
        func placing<V: View>(_ view: V) -> any View { view.defaultAppStorage(store) }
        return inner.content(of: content, parent: node).map { placing($0) }
    }
}

public extension Scene {
    nonisolated func defaultAppStorage(_ store: UserDefaults) -> some Scene {
        AppStorageScene(content: self, store: store)
    }
}
