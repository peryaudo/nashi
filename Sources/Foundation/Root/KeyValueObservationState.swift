// SPDX-License-Identifier: Apache-2.0
// Registration and delivery for Foundation/KVO.

import ObjectiveC
import Glibc

@_silgen_name("_NashiKVOSubclass")
private func notifyingSubclass(_ original: AnyClass) -> AnyClass

@_silgen_name("_NashiKVOInstallSetter")
private func installSetter(_ original: AnyClass, _ subclass: AnyClass, _ key: NSString,
                           _ underscored: Bool) -> Selector?

@_silgen_name("_NashiKVOInstallCollectionAccessors")
private func installCollectionAccessors(_ object: NSObject, _ original: AnyClass, _ subclass: AnyClass, _ key: NSString)

private final class WatchedKey {
    weak var object: NSObject?
    weak var registration: KVORegistration?
    let key: String
    let direct: Bool
    let rebind: Bool
    let automatic: Bool

    init(_ object: NSObject, _ key: String, registration: KVORegistration,
         direct: Bool, rebind: Bool, automatic: Bool) {
        self.object = object
        self.key = key
        self.registration = registration
        self.direct = direct
        self.rebind = rebind
        self.automatic = automatic
    }
}

internal final class KVORegistration {
    weak var root: NSObject?
    weak var observer: NSObject?
    let path: String
    let options: NSKeyValueObservingOptions
    let context: UnsafeMutableRawPointer?
    let automatic: Bool?
    let dependencies: [String]
    fileprivate var links: [WatchedKey] = []
    fileprivate var active = true

    fileprivate init(_ root: NSObject, _ observer: NSObject, _ path: String,
                     _ options: NSKeyValueObservingOptions, _ context: UnsafeMutableRawPointer?,
                     automatic: Bool?, dependencies: [String]) {
        self.root = root
        self.observer = observer
        self.path = path
        self.options = options
        self.context = context
        self.automatic = automatic
        self.dependencies = dependencies
    }

    fileprivate func send(_ change: Change, prior: Bool = false) {
        guard let (root, observer) = synchronized({ () -> (NSObject, NSObject)? in
            guard active, let root else { return nil }
            guard let observer else {
                fatalError("Key-value observer was deallocated while still registered")
            }
            return (root, observer)
        }) else { return }
        var dictionary: [NSKeyValueChangeKey: Any] = [.kindKey: NSNumber(value: change.kind.rawValue)]
        dictionary[.indexesKey] = change.indexes
        dictionary[.oldKey] = change.oldValue
        if !prior || change.newValueKnownBeforeMutation {
            dictionary[.newKey] = change.newValue
        }
        if prior { dictionary[.notificationIsPriorKey] = NSNumber(value: true) }
        observer.observeValue(forKeyPath: path, of: root, change: dictionary, context: context)
    }

    fileprivate func value() -> Any {
        root?.value(forKeyPath: path) ?? NSNull()
    }
}

private struct Change {
    let kind: NSKeyValueChange
    let indexes: NSIndexSet?
    var oldValue: Any?
    var newValue: Any?
    var newValueKnownBeforeMutation = false
}

private struct Delivery {
    let registration: KVORegistration
    let change: Change
    let refresh: Bool
}

private struct PendingChange {
    let key: String
    let deliveries: [Delivery]
}

private final class ObservationState: NSObject {
    let original: AnyClass
    var registrations: [KVORegistration] = []
    var links: [WatchedKey] = []
    var selectors: [Selector: String] = [:]
    var pending: [pthread_t: [PendingChange]] = [:]
    var suppressed: [pthread_t: [String: Int]] = [:]
    var info: UnsafeMutableRawPointer?
    var notifyingClass: AnyClass?
    var published = false

    init(original: AnyClass) {
        self.original = original
        super.init()
    }

    deinit {
        synchronized {
            for registration in registrations {
                registration.active = false
                detachRegistration(registration)
            }
        }
    }
}

private let observationLock = NSRecursiveLock()
private nonisolated(unsafe) var originalClasses: [ObjectIdentifier: AnyClass] = [:]

internal func kvoOriginalClass(_ cls: AnyClass) -> AnyClass {
    synchronized { originalClasses[ObjectIdentifier(cls)] ?? cls }
}
private nonisolated(unsafe) var observationStateKey: UInt8 = 0

private func synchronized<T>(_ body: () -> T) -> T {
    observationLock.lock()
    defer { observationLock.unlock() }
    return body()
}

private func state(_ object: NSObject) -> ObservationState? {
    objc_getAssociatedObject(object, &observationStateKey) as? ObservationState
}

private func ensureState(_ object: NSObject) -> ObservationState {
    if let existing = state(object) { return existing }
    let new = ObservationState(original: object_getClass(object)!)
    objc_setAssociatedObject(object, &observationStateKey, new, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    return new
}

private func updateInfo(_ object: NSObject, _ state: ObservationState) {
    let observed = !state.registrations.isEmpty || !state.links.isEmpty
    if !observed, let subclass = state.notifyingClass, object_getClass(object) == subclass {
        object_setClass(object, state.original)
    }
    if state.published != observed {
        state.published = observed
        object.observationInfo = observed ? Unmanaged.passUnretained(state).toOpaque() : nil
    }
}

private func detach(_ links: [WatchedKey]) {
    for link in links {
        if let object = link.object, let state = state(object) {
            state.links.removeAll { $0 === link || $0.registration == nil }
            updateInfo(object, state)
        }
    }
}

private func refreshLinks(_ registration: KVORegistration) {
    guard let root = registration.root else { return }
    var previous = registration.links
    registration.links = []
    var visited: [ObjectIdentifier: Set<String>] = [:]

    func follow(_ object: NSObject, _ path: String, direct: Bool, automatic: Bool?, extra: [String]) {
        let parts = path.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        guard let first = parts.first else { return }
        let key = String(first)
        let terminal = parts.count == 1
        guard visited[ObjectIdentifier(object), default: []].insert(path).inserted else { return }

        let state = ensureState(object)
        let cls = state.original as! NSObject.Type
        let link: WatchedKey
        if let index = previous.firstIndex(where: {
            $0.object === object && $0.key == key && $0.direct == (direct && terminal) && $0.rebind == !terminal
        }) {
            link = previous.remove(at: index)
        } else {
            // U26: the first link establishes automatic notification for this object and key.
            let automatic = state.links.first { $0.key == key && $0.registration?.active == true }?.automatic
                ?? (terminal ? automatic : nil)
                ?? cls.automaticallyNotifiesObservers(forKey: key)
            link = WatchedKey(object, key, registration: registration,
                              direct: direct && terminal, rebind: !terminal, automatic: automatic)
            state.links.append(link)
            let subclass: AnyClass = notifyingSubclass(state.original)
            originalClasses[ObjectIdentifier(subclass)] = state.original
            state.notifyingClass = subclass
            if automatic {
                for underscored in [false, true] {
                    if let selector = installSetter(state.original, subclass, key as NSString, underscored) {
                        state.selectors[selector] = key
                    }
                }
                installCollectionAccessors(object, state.original, subclass, key as NSString)
            }
            if object_getClass(object) != subclass { object_setClass(object, subclass) }
            updateInfo(object, state)
        }
        registration.links.append(link)
        if !terminal, let next = object.value(forKey: key) as? NSObject {
            follow(next, String(parts[1]), direct: direct, automatic: nil, extra: [])
        }
        for dependency in cls.keyPathsForValuesAffectingValue(forKey: key).sorted() + extra {
            follow(object, dependency, direct: false, automatic: nil, extra: [])
        }
    }

    if registration.active {
        follow(root, registration.path, direct: true, automatic: registration.automatic, extra: registration.dependencies)
    }
    detach(previous)
}

@discardableResult
internal func addKVO(_ root: NSObject, _ observer: NSObject, _ path: String,
                     _ options: NSKeyValueObservingOptions, _ context: UnsafeMutableRawPointer?,
                     automatic: Bool? = nil, dependencies: [String] = []) -> KVORegistration {
    let registration = KVORegistration(root, observer, path, options, context,
                                       automatic: automatic, dependencies: dependencies)
    synchronized {
        let state = ensureState(root)
        state.registrations.append(registration)
        refreshLinks(registration)
        updateInfo(root, state)
    }
    if options.contains(.initial) {
        registration.send(Change(kind: .setting, indexes: nil,
                                 newValue: options.contains(.new) ? registration.value() : nil))
    }
    return registration
}

private func detachRegistration(_ registration: KVORegistration) {
    let links = registration.links
    registration.links = []
    detach(links)
}

private func remove(_ registration: KVORegistration) {
    guard registration.active else { return }
    registration.active = false
    let root = registration.root
    let rootState = root.flatMap(state)
    rootState?.registrations.removeAll { $0 === registration }
    detachRegistration(registration)
    if let root, let rootState { updateInfo(root, rootState) }
}

internal func removeKVO(_ registration: KVORegistration) {
    synchronized { remove(registration) }
}

@_cdecl("_NashiKVOAdd")
internal func addStringKVO(_ root: NSObject, _ observer: NSObject, _ path: NSString,
                           _ options: UInt, _ context: UnsafeMutableRawPointer?) {
    addKVO(root, observer, path as String, NSKeyValueObservingOptions(rawValue: options), context)
}

@_cdecl("_NashiKVORemove")
internal func removeStringKVO(_ root: NSObject, _ observer: NSObject, _ path: NSString,
                              _ context: UnsafeMutableRawPointer?, _ matchContext: Bool) {
    synchronized {
        guard let registration = state(root)?.registrations.last(where: {
            $0.observer === observer && $0.path == path as String && (!matchContext || $0.context == context)
        }) else {
            fatalError("NSRangeException: no matching key-value observation for \(path)")
        }
        remove(registration)
    }
}

@_cdecl("_NashiKVOOriginalClass")
internal func originalKVOClass(_ object: NSObject) -> AnyClass {
    synchronized { state(object)?.original ?? object_getClass(object)! }
}

@_cdecl("_NashiKVOGetInfo")
internal func getKVOInfo(_ object: NSObject) -> UnsafeMutableRawPointer? {
    synchronized { state(object)?.info }
}

@_cdecl("_NashiKVOSetInfo")
internal func setKVOInfo(_ object: NSObject, _ info: UnsafeMutableRawPointer?) {
    synchronized { ensureState(object).info = info }
}

@_cdecl("_NashiKVORecordSelector")
internal func recordKVOSelector(_ object: NSObject, _ key: NSString, _ selector: Selector) {
    state(object)?.selectors[selector] = key as String
}

private func hasAutomaticKVO(_ state: ObservationState, _ key: String, _ thread: pthread_t) -> Bool {
    guard state.suppressed[thread]?[key] == nil else { return false }
    return state.links.contains { $0.key == key && $0.automatic && $0.registration?.active == true }
}

@_cdecl("_NashiKVOHasAutomatic")
internal func hasAutomaticKVO(_ object: NSObject, _ key: NSString) -> Bool {
    synchronized {
        guard let state = state(object) else { return false }
        return hasAutomaticKVO(state, key as String, pthread_self())
    }
}

@_cdecl("_NashiKVOAutomaticKey")
internal func automaticKey(_ object: NSObject, _ selector: Selector) -> NSString? {
    synchronized { state(object)?.selectors[selector].map { $0 as NSString } }
}

@_cdecl("_NashiKVOSuppress")
internal func suppressKVO(_ object: NSObject, _ key: NSString, _ suppress: Bool) {
    synchronized {
        guard let state = state(object) else { return }
        let thread = pthread_self()
        let name = key as String
        let count = (state.suppressed[thread]?[name] ?? 0) + (suppress ? 1 : -1)
        if count > 0 {
            state.suppressed[thread, default: [:]][name] = count
        } else {
            state.suppressed[thread]?.removeValue(forKey: name)
            if state.suppressed[thread]?.isEmpty == true { state.suppressed.removeValue(forKey: thread) }
        }
    }
}

private func indexedValue(_ value: Any, _ indexes: NSIndexSet) -> NSArray {
    let elements: [Any]
    if let ordered = value as? NSOrderedSet {
        elements = indexes.map { ordered.object(at: $0) }
    } else {
        let array = value as! NSArray
        elements = indexes.map { array.object(at: $0) }
    }
    return NSArray(array: elements)
}

private func capture(_ registration: KVORegistration, kind: NSKeyValueChange,
                     indexes: NSIndexSet?, mutation: NSKeyValueSetMutationKind?, objects: NSSet?) -> Change {
    var change = Change(kind: kind, indexes: indexes)
    let wantsOld = registration.options.contains(.old)
    let wantsNew = registration.options.contains(.new)
    if let mutation, let objects {
        switch mutation {
        case .union: change = Change(kind: .insertion, indexes: nil)
        case .minus, .intersect: change = Change(kind: .removal, indexes: nil)
        case .set: change = Change(kind: .replacement, indexes: nil)
        default: preconditionFailure("Invalid key-value set mutation")
        }
        if wantsOld || (wantsNew && change.kind != .removal) {
            guard let before = registration.value() as? NSSet else {
                fatalError("NSInvalidArgumentException: key-value set mutation requires a set")
            }
            if wantsOld && change.kind != .insertion {
                let removed = before.allObjects.filter {
                    mutation == .minus ? objects.contains($0) : !objects.contains($0)
                }
                change.oldValue = NSSet(array: removed)
            }
            if wantsNew && change.kind != .removal {
                change.newValue = NSSet(array: objects.allObjects.filter { !before.contains($0) })
            }
        }
        change.newValueKnownBeforeMutation = true
    } else if wantsOld && kind != .insertion {
        let old = registration.value()
        change.oldValue = indexes.map { indexedValue(old, $0) } ?? old
    }
    return change
}

private struct Reception {
    let registration: KVORegistration
    var direct = false
    var rebind = false
}

private func begin(_ object: NSObject, _ key: String, _ kind: NSKeyValueChange,
                   _ indexes: NSIndexSet?, _ mutation: NSKeyValueSetMutationKind?, _ objects: NSSet?,
                   automatic: Bool) -> Bool {
    let thread = pthread_self()
    let receptions: [Reception]? = synchronized {
        guard let state = state(object) else { return nil }
        if automatic && !hasAutomaticKVO(state, key, thread) { return nil }
        var receptions: [Reception] = []
        var positions: [ObjectIdentifier: Int] = [:]
        for link in state.links where link.key == key {
            guard let registration = link.registration, registration.active else {
                continue
            }
            let id = ObjectIdentifier(registration)
            let index = positions[id] ?? receptions.count
            if index == receptions.count {
                positions[id] = index
                receptions.append(Reception(registration: registration))
            }
            if link.direct { receptions[index].direct = true }
            if link.rebind { receptions[index].rebind = true }
        }
        return receptions
    }
    guard let receptions else { return false }
    let deliveries = receptions.compactMap { reception -> Delivery? in
        let registration = reception.registration
        guard let root = registration.root else { return nil }
        let change = withExtendedLifetime(root) {
            capture(registration, kind: reception.direct ? kind : .setting,
                    indexes: reception.direct ? indexes : nil,
                    mutation: reception.direct ? mutation : nil, objects: objects)
        }
        return Delivery(registration: registration, change: change, refresh: reception.rebind)
    }
    synchronized {
        state(object)?.pending[thread, default: []].append(PendingChange(key: key, deliveries: deliveries))
    }
    for delivery in deliveries where delivery.registration.options.contains(.prior) {
        delivery.registration.send(delivery.change, prior: true)
    }
    return true
}

@_cdecl("_NashiKVOBegin")
internal func beginKVO(_ object: NSObject, _ key: NSString, _ kind: UInt,
                       _ indexes: NSIndexSet?, _ mutation: UInt, _ objects: NSSet?) {
    _ = begin(object, key as String, NSKeyValueChange(rawValue: kind)!, indexes,
              mutation == 0 ? nil : NSKeyValueSetMutationKind(rawValue: mutation), objects, automatic: false)
}

@_cdecl("_NashiKVOBeginAutomatic")
internal func beginAutomaticKVO(_ object: NSObject, _ key: NSString, _ kind: UInt,
                                _ indexes: NSIndexSet?, _ mutation: UInt, _ objects: NSSet?) -> Bool {
    begin(object, key as String, NSKeyValueChange(rawValue: kind)!, indexes,
          mutation == 0 ? nil : NSKeyValueSetMutationKind(rawValue: mutation), objects, automatic: true)
}

@_cdecl("_NashiKVOEnd")
internal func endKVO(_ object: NSObject, _ key: NSString) {
    let name = key as String
    let deliveries: [Delivery] = synchronized {
        let thread = pthread_self()
        guard let state = state(object), let index = state.pending[thread]?.lastIndex(where: { $0.key == name }),
              let pending = state.pending[thread]?.remove(at: index) else { return [] }
        if state.pending[thread]?.isEmpty == true { state.pending.removeValue(forKey: thread) }
        for delivery in pending.deliveries where delivery.refresh && delivery.registration.active {
            refreshLinks(delivery.registration)
        }
        return pending.deliveries
    }
    let completed = deliveries.map { delivery in
        let registration = delivery.registration
        var change = delivery.change
        if synchronized({ registration.active }) && registration.options.contains(.new)
            && !change.newValueKnownBeforeMutation && change.kind != .removal {
            let new = registration.value()
            change.newValue = change.indexes.map { indexedValue(new, $0) } ?? new
        }
        return (registration, change)
    }
    for (registration, change) in completed.reversed() {
        registration.send(change)
    }
}
