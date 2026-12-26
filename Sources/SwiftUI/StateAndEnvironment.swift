// SPDX-License-Identifier: Apache-2.0

@_spi(Reflection) import Swift
import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

internal final class EvaluationLocal<Value>: @unchecked Sendable {
    private let key: String
    private let initial: Value
    init(_ name: String, initial: Value) {
        key = "Nashi.SwiftUI.\(name)"
        self.initial = initial
    }
    var value: Value { Thread.current.threadDictionary[key] as? Value ?? initial }
    func withValue<T>(_ value: Value, _ body: () -> T) -> T {
        let dictionary = Thread.current.threadDictionary
        let previous = dictionary[key]
        dictionary[key] = value as Any
        defer { dictionary[key] = previous }
        return body()
    }
}

internal enum EvaluationContext {
    private final class Scope {
        let node: ViewNode
        let deferredOwner: ViewNode?
        let bindingReads = BindingReadScope()
        init(node: ViewNode, deferredOwner: ViewNode?) {
            self.node = node
            self.deferredOwner = deferredOwner
        }
    }
    private static let active = EvaluationLocal<Scope?>("EvaluationContext", initial: nil)
    private static var scope: Scope? { active.value }
    static var node: ViewNode? { scope?.node }
    static var bindingReads: BindingReadScope? { scope?.bindingReads }
    static let deferredOwner = EvaluationLocal<ViewNode?>("DeferredOwner", initial: nil)
    static let mountedBindingRead = EvaluationLocal("MountedBindingRead", initial: false)
    static var readingDeferredOwner: ViewNode? { scope?.deferredOwner }
    static var closureOwner: WeakNode? { (readingDeferredOwner ?? node).map(WeakNode.init) }
    static let environmentLookup = EvaluationLocal<EnvironmentLookup?>("EnvironmentLookup", initial: nil)
    static let overlaysContent = EvaluationLocal("OverlaysContent", initial: false)

    static func evaluate<T>(on node: ViewNode, _ body: () -> T) -> T {
        active.withValue(Scope(node: node, deferredOwner: deferredOwner.value)) { node.observing("evaluation", body) }
    }

    static func atRoot<T>(_ body: () -> T) -> T {
        deferredOwner.withValue(nil) {
            overlaysContent.withValue(false, body)
        }
    }
}

internal final class EnvironmentLookup: @unchecked Sendable {
    private var usedDefault = false
    private var defaults: [ObjectIdentifier: Any] = [:]
    var readDefault: Bool { usedDefault }
    func beginNext() { usedDefault = false }
    func defaultValue<K: EnvironmentKey>(for key: K.Type) -> K.Value {
        usedDefault = true
        let id = ObjectIdentifier(key)
        if let value = defaults[id] { return value as! K.Value }
        let value = K.defaultValue
        defaults[id] = value as Any
        return value
    }
}

internal final class BindingReadScope: @unchecked Sendable {
    private let lock = NSLock()
    private var values: [ObjectIdentifier: Any] = [:]

    func value<Value>(_ key: ObjectIdentifier, read: () -> Value) -> Value {
        if let cached = lock.withLock({ values[key] }) { return cached as! Value }
        let value = read()
        lock.withLock { values[key] = value as Any }
        return value
    }

    func remove(_ key: ObjectIdentifier) {
        lock.withLock { _ = values.removeValue(forKey: key) }
    }
}

internal struct BindingIndex: Equatable {
    private let value: Any
    private let compare: (Any) -> Bool
    init<I: Equatable>(_ value: I) {
        self.value = value
        self.compare = { ($0 as? I) == value }
    }
    static func == (lhs: Self, rhs: Self) -> Bool { lhs.compare(rhs.value) }
}

internal enum BindingProjection: Equatable {
    case member(AnyKeyPath)
    case index(BindingIndex)
    case optional, unwrapped, hashable
}

@usableFromInline internal struct BindingLocation: Equatable {
    let root: AnyObject?
    var path: [BindingProjection] = []
    @usableFromInline static func == (lhs: Self, rhs: Self) -> Bool { lhs.root === rhs.root && lhs.path == rhs.path }
    func projected(_ component: BindingProjection) -> Self {
        var copy = self
        copy.path.append(component)
        return copy
    }
}

private final class BindingReadIdentity {}
internal final class BindingIdentity {}

@usableFromInline internal final class WeakNode {
    weak var value: ViewNode?
    init(_ value: ViewNode) { self.value = value }
}

private protocol OptionalEnvironmentValue {}
extension Optional: OptionalEnvironmentValue {}
private protocol EnvironmentMountProperty {}
extension Environment: EnvironmentMountProperty {}

internal func containsEnvironmentFields<V>(_ value: V) -> Bool {
    var contains = false
    _forEachFieldWithKeyPath(of: V.self, options: _EachFieldOptions(rawValue: 1 << 1)) { _, path in
        let field = value[keyPath: path]
        if field is any EnvironmentMountProperty {
            contains = true
        } else if let dynamic = field as? any DynamicProperty, !(dynamic is any MountProperty) {
            contains = containsEnvironmentFields(dynamic)
        }
        return !contains
    }
    return contains
}

internal protocol MountProperty {
    func sameInput(as other: Any) -> Bool
    @MainActor mutating func mount(on node: ViewNode, slot: [Int], environment: EnvironmentValues, inputChanged: Bool)
}

@usableFromInline internal final class StateStorage<Value> {
    let initial: Value
    private var storedValue: Value
    private let lock = NSRecursiveLock()
    private weak var node: ViewNode?
    private var attached = false
    private var readers: [ObjectIdentifier: WeakNode] = [:]
    private var hasCompared = false

    init(_ value: Value) {
        initial = value
        storedValue = value
    }

    var value: Value {
        lock.withLock { storedValue }
    }

    func sameInput(as other: Any) -> Bool {
        guard let other = other as? StateStorage<Value> else { return false }
        return self === other || equal(initial, other.initial)
    }

    func read() -> Value {
        lock.withLock {
            if let reader = EvaluationContext.node {
                readers[ObjectIdentifier(reader)] = WeakNode(reader)
                if !EvaluationContext.mountedBindingRead.value, let node {
                    readers[ObjectIdentifier(node)] = WeakNode(node)
                }
            }
            if let owner = EvaluationContext.readingDeferredOwner {
                readers[ObjectIdentifier(owner)] = WeakNode(owner)
            }
            return storedValue
        }
    }

    func write(_ value: Value) {
        // A state assignment while evaluating the view is not applied to the mounted graph.
        guard EvaluationContext.node == nil else { return }
        let targets = lock.withLock {
            // State of a view that is gone keeps what a task still holding it writes.
            guard node != nil else {
                if attached { storedValue = value }
                return [ViewNode]()
            }
            let changed = !equal(storedValue, value, structural: !hasCompared, firstComparison: hasCompared ? .none : .state)
            hasCompared = true
            if changed { AnimationDriver.willReplace(self, storedValue, in: node) }
            storedValue = value
            guard changed else { return [ViewNode]() }
            readers = readers.filter { $0.value.value != nil }
            return readers.values.compactMap { $0.value }
        }
        // A write that no view reads brings no pass, and so says nothing of a later change of an `id`.
        let writer = targets.isEmpty ? nil : TaskWriter.current
        let write = writer?.noteWrite()
        for reader in targets { reader.inputChanged() }
        if let writer, let write { writer.expire(write) }
    }

    @MainActor func attach(to node: ViewNode) {
        lock.withLock {
            self.node = node
            attached = true
        }
    }
}

@usableFromInline internal final class EnvironmentStorage<Value> {
    let keyPath: KeyPath<EnvironmentValues, Value>
    var environment = EnvironmentValues()
    var wasRead = false
    private var refreshedDefault = false
    private var hasCompared = false
    init(_ keyPath: KeyPath<EnvironmentValues, Value>) { self.keyPath = keyPath }
    func sameInput(as other: Any) -> Bool {
        (other as? EnvironmentStorage<Value>)?.keyPath == keyPath
    }
    func read() -> Value {
        wasRead = true
        return environment[keyPath: keyPath]
    }
    @MainActor func mount(on node: ViewNode, slot: [Int], environment: EnvironmentValues, inputChanged: Bool) {
        if keyPath as AnyKeyPath == \EnvironmentValues.dismissSearch {
            environment[SearchSessionKey.self]?.observeDismissAction()
        }
        if (node.environments[slot] as? EnvironmentStorage<Value>) === self {
            if inputChanged { refreshObjectReader(on: node, slot: slot) }
            let refreshDefault = inputChanged && wasRead && !refreshedDefault && Value.self is any OptionalEnvironmentValue.Type
            if !refreshDefault && self.environment.sameAssignments(as: environment, structural: !hasCompared) {
                if inputChanged { hasCompared = true }
                return
            }
            let lookup = EnvironmentLookup()
            let previous = EvaluationContext.environmentLookup.withValue(lookup) { self.environment[keyPath: keyPath] }
            lookup.beginNext()
            let next = EvaluationContext.environmentLookup.withValue(lookup) { environment[keyPath: keyPath] }
            let changed = !equalEnvironmentValue(previous, next, structural: !hasCompared)
            if changed {
                node.dirty = true
            }
            let valueChanged = !equalEnvironmentValue(previous, next)
            if changed || inputChanged { hasCompared = true }

            // ViewCore E3: an optional default reader refreshes once when its input is revisited.
            if refreshDefault && lookup.readDefault {
                refreshedDefault = true
                node.dirty = true
            }
            if valueChanged { self.environment = environment }
        } else {
            self.environment = environment
            if isFunction(Value.self) {
                node.needsInstallationRefresh = true
            } else if Value.self is AnyObject.Type {
                let lookup = EnvironmentLookup()
                let initial = EvaluationContext.environmentLookup.withValue(lookup) { environment[keyPath: keyPath] }
                if lookup.readDefault && !equal(initial, environment[keyPath: keyPath]) {
                    node.needsInstallationRefresh = true
                }
            }
        }
        node.environments[slot] = self
    }
}

extension Binding: MountProperty {
    internal func sameInput(as other: Any) -> Bool {
        guard let other = other as? Binding<Value>, location == other.location else { return false }
        return equal(initial, other.initial)
    }

    @MainActor internal mutating func mount(on node: ViewNode, slot: [Int], environment: EnvironmentValues, inputChanged: Bool) {
        if inputChanged, location.root == nil,
           node.refreshedConstants.insert(slot).inserted {
            node.dirty = true
        }
        let read = self.read, setter = write
        let getter = { EvaluationContext.mountedBindingRead.withValue(true, read) }
        let identity = BindingReadIdentity()
        self = Binding(read: {
            if let scope = EvaluationContext.bindingReads {
                return scope.value(ObjectIdentifier(identity), read: getter)
            }
            return getter()
        }, write: {
            let key = ObjectIdentifier(identity)
            EvaluationContext.bindingReads?.remove(key)
            setter($0)
            EvaluationContext.bindingReads?.remove(key)
        }, initial: initial, location: location)
    }
}

extension State: MountProperty {
    internal func sameInput(as other: Any) -> Bool {
        guard let other = other as? State<Value> else { return false }
        return storage.sameInput(as: other.storage)
    }
    @MainActor internal mutating func mount(on node: ViewNode, slot: [Int], environment: EnvironmentValues, inputChanged: Bool) {
        if let existing = node.states[slot] as? StateStorage<Value> {
            storage = existing
        } else {
            let mounted = StateStorage(storage.initial)
            mounted.attach(to: node)
            node.states[slot] = mounted
            storage = mounted
        }
    }
}
extension Environment: MountProperty {
    internal func sameInput(as other: Any) -> Bool {
        guard let other = other as? Environment<Value> else { return false }
        return storage.sameInput(as: other.storage)
    }
    @MainActor internal mutating func mount(on node: ViewNode, slot: [Int], environment: EnvironmentValues, inputChanged: Bool) {
        if let existing = node.environments[slot] as? EnvironmentStorage<Value>, existing.keyPath == storage.keyPath {
            storage = existing
        } else {
            storage = EnvironmentStorage(storage.keyPath)
        }
        storage.mount(on: node, slot: slot, environment: environment, inputChanged: inputChanged)
    }
}

internal nonisolated struct EnvironmentValueView<Content: View, Value>: View, LayoutView, InitialInputRefresh {
    let content: Content
    let keyPath: WritableKeyPath<EnvironmentValues, Value>
    let value: Value
    var requiresInitialRefresh: Bool { containsEnvironmentFields(content) }
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if node.inputRevision != revision || node.environmentInput?.sameAssignments(as: environment, structural: true) != true {
            var next = environment
            next[keyPath: keyPath] = value
            node.environmentInput = environment
            node.environmentOutput = next
            node.inputRevision = revision
        }
        return engine.build(content, node: node.child(0), environment: node.environmentOutput!, revision: revision)
    }
}

internal nonisolated struct EnvironmentView<Content: View, Value>: View, LayoutView, InitialInputRefresh {
    let content: Content
    let keyPath: WritableKeyPath<EnvironmentValues, Value>
    let transform: (inout Value) -> Void
    let closureOwner: WeakNode?
    var requiresInitialRefresh: Bool { containsEnvironmentFields(content) }
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if node.dirty || node.inputRevision != revision || node.environmentInput?.sameAssignments(as: environment, structural: true) != true {
            node.dirty = false
            let initial = node.environmentOutput == nil
            let next = EvaluationContext.deferredOwner.withValue(closureOwner?.value) {
                EvaluationContext.evaluate(on: node) {
                    var next = environment
                    if initial {
                        var installation = environment
                        transform(&installation[keyPath: keyPath])
                    }
                    transform(&next[keyPath: keyPath])
                    return next
                }
            }
            node.environmentInput = environment
            node.environmentOutput = next
            node.inputRevision = revision
        }
        return engine.build(content, node: node.child(0), environment: node.environmentOutput!, revision: revision)
    }
}
