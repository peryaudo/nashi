// SPDX-License-Identifier: Apache-2.0

@_spi(Reflection) import Swift
import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

// The Swift standard library's raw reflection operations bypass CustomReflectable.
// Their Swift calling conventions are declared in ReflectionMirror.swift and OutputStream.swift.
private typealias ReflectionNameFree = @convention(c) (UnsafePointer<CChar>?) -> Void

@_silgen_name("swift_reflectionMirror_displayStyle")
private func reflectionStyle<T>(_ value: T) -> CChar

@_silgen_name("swift_reflectionMirror_count")
private func reflectionCount<T>(_ value: T, type: Any.Type) -> Int

@_silgen_name("swift_reflectionMirror_subscript")
private func reflectionChild<T>(of value: T, type: Any.Type, index: Int,
                                outName: UnsafeMutablePointer<UnsafePointer<CChar>?>,
                                outFreeFunc: UnsafeMutablePointer<ReflectionNameFree?>) -> Any

@_silgen_name("swift_EnumCaseName")
private func reflectionEnumCase<T>(_ value: T) -> UnsafePointer<CChar>?

private func storedChild(_ value: Any, at index: Int) -> (label: String?, value: Any) {
    var name: UnsafePointer<CChar>?
    var free: ReflectionNameFree?
    let child = reflectionChild(of: value, type: type(of: value), index: index,
                                outName: &name, outFreeFunc: &free)
    defer { free?(name) }
    return (name.flatMap { String(validatingCString: $0) }, child)
}

private struct ReflectionField<Value> { let value: Value }

private func metadataKind<T>(_: T.Type) -> _MetadataKind? {
    var result: _MetadataKind?
    _forEachField(of: ReflectionField<T>.self) { _, _, _, kind in
        result = kind
        return false
    }
    return result
}

private func isFunction<T>(_ type: T.Type) -> Bool { metadataKind(type) == .function }

private func hasFunctionPayload(_ value: Any) -> Bool {
    let dynamicType = type(of: value)
    if isFunction(dynamicType) { return true }
    let style = UnicodeScalar(Int(reflectionStyle(value)))
    guard style == "e" || style == "t" else { return false }
    return (0..<reflectionCount(value, type: type(of: value))).contains {
        hasFunctionPayload(storedChild(value, at: $0).value)
    }
}

private func sameFieldBytes<T, F>(_ lhs: T, _ rhs: T, offset: Int, type: F.Type) -> Bool {
    guard offset >= 0, offset <= MemoryLayout<T>.size,
          MemoryLayout<F>.size <= MemoryLayout<T>.size - offset else { return false }
    let range = offset..<(offset + MemoryLayout<F>.size)
    return withUnsafeBytes(of: lhs) { left in
        withUnsafeBytes(of: rhs) { right in
            left[range].elementsEqual(right[range])
        }
    }
}

private func compareDynamicRepresentation(_ lhs: Any, _ rhs: Any) -> (same: Bool, hasPadding: Bool) {
    guard type(of: lhs) == type(of: rhs) else { return (false, false) }
    func compare<T>(_: T.Type) -> (same: Bool, hasPadding: Bool) {
        guard metadataKind(T.self) != .existential,
              let lhs = lhs as? T, let rhs = rhs as? T else { return (false, false) }
        return compareRepresentation(lhs, rhs)
    }
    let dynamicType = type(of: lhs)
    return compare(dynamicType)
}

// Raw enum storage can preserve a function that reflection reabstracts.
// Before accepting matching bytes, ensure the other payload fields are comparable.
private func hasComparablePayload(_ value: Any) -> Bool {
    let dynamicType = type(of: value)
    if isFunction(dynamicType) { return true }
    let style = UnicodeScalar(Int(reflectionStyle(value)))
    if style == "e" || style == "t" {
        if style == "e", reflectionEnumCase(value) == nil { return false }
        return (0..<reflectionCount(value, type: dynamicType)).allSatisfy {
            hasComparablePayload(storedChild(value, at: $0).value)
        }
    }
    return compareDynamicRepresentation(value, value).same
}

private func compareRepresentation<T>(_ lhs: T, _ rhs: T) -> (same: Bool, hasPadding: Bool) {
    if let lhs = lhs as? Any.Type, let rhs = rhs as? Any.Type {
        return (lhs == rhs, false)
    }
    if T.self is AnyObject.Type {
        return ((lhs as AnyObject) === (rhs as AnyObject), false)
    }
    guard let kind = metadataKind(T.self) else { return (false, false) }
    if kind == .existential {
        return compareDynamicRepresentation(lhs as Any, rhs as Any)
    }
    if kind != .struct && kind != .tuple {
        guard kind == .function || kind == .enum || kind == .optional || kind == .opaque else {
            return (false, false)
        }
        if kind == .enum || kind == .optional {
            guard hasComparablePayload(lhs) else { return (false, false) }
        }
        return (sameFieldBytes(lhs, rhs, offset: 0, type: T.self), false)
    }
    let count = reflectionCount(lhs, type: T.self)
    guard count > 0 || MemoryLayout<T>.size == 0 else { return (false, false) }
    var index = 0
    var same = true
    var hasPadding = false
    var end = 0
    let complete = _forEachField(of: T.self) { _, offset, type, kind in
        guard index < count else { return false }
        defer { index += 1 }
        func compare<F>(_: F.Type) {
            guard offset >= 0, offset <= MemoryLayout<T>.size,
                  MemoryLayout<F>.size <= MemoryLayout<T>.size - offset else { same = false; return }
            if offset > end { hasPadding = true }
            end = offset + MemoryLayout<F>.size
            // Reflection loads non-strong reference storage correctly. Only compare
            // raw field bytes when a function may be reabstracted by reflection.
            let left = storedChild(lhs, at: index).value
            let right = storedChild(rhs, at: index).value
            if kind == .function || ((kind == .enum || kind == .optional) && hasFunctionPayload(left)) {
                same = same && (kind == .function || hasComparablePayload(left))
                    && sameFieldBytes(lhs, rhs, offset: offset, type: F.self)
                return
            }
            // Existential storage has its own layout. Reflect the concrete values
            // without repacking them into the declared protocol field type.
            let comparison: (same: Bool, hasPadding: Bool)
            if kind == .existential || kind == .existentialMetatype {
                comparison = compareDynamicRepresentation(left, right)
            } else {
                guard let left = left as? F, let right = right as? F else { same = false; return }
                comparison = compareRepresentation(left, right)
            }
            same = same && comparison.same
            hasPadding = hasPadding || comparison.hasPadding
        }
        compare(type)
        return same
    }
    guard complete, index == count else { return (false, hasPadding) }
    return (same, hasPadding || end < MemoryLayout<T>.size)
}

private func sameRepresentation<T>(_ lhs: T, _ rhs: T) -> Bool {
    compareRepresentation(lhs, rhs).same
}

private enum FirstComparison {
    case none, state, input
}

private func compareReferenceBacked<T>(_ lhs: Any, _ rhs: Any, type: T.Type, firstComparison: FirstComparison) -> Bool? {
    guard !_isPOD(T.self), let lhs = lhs as? T, let rhs = rhs as? T else { return nil }
    guard firstComparison != .none else { return true }
    let comparison = compareRepresentation(lhs, rhs)
    // The first comparison of a nontrivial value with an alignment gap refreshes the body.
    return comparison.same && !comparison.hasPadding
}

// Compare stored function representations before reflection can reabstract them.
private func functionFields<T>(_ lhs: Any, _ rhs: Any, type: T.Type, firstInputComparison: Bool) -> [Int: Bool]? {
    let kind = metadataKind(T.self)
    guard kind == .struct || kind == .tuple,
          let lhs = lhs as? T, let rhs = rhs as? T else { return nil }
    var result: [Int: Bool] = [:]
    var index = 0
    let count = reflectionCount(lhs, type: T.self)
    guard count > 0 || MemoryLayout<T>.size == 0 else { return nil }
    let complete = _forEachField(of: T.self) { _, offset, type, kind in
        guard index < count else { return false }
        defer { index += 1 }
        if kind == .function {
            result[index] = sameFieldBytes(lhs, rhs, offset: offset, type: type)
        } else if kind == .enum || kind == .optional {
            let left = storedChild(lhs, at: index).value
            if !(left is any Equatable) && hasFunctionPayload(left) {
                if hasComparablePayload(left) && sameFieldBytes(lhs, rhs, offset: offset, type: type) {
                    result[index] = true
                } else if firstInputComparison {
                    result[index] = false
                }
            }
        }
        return true
    }
    return complete && index == count ? result : nil
}

private func equalFunction<T>(_ lhs: Any, _ rhs: Any, type: T.Type) -> Bool {
    guard let lhs = lhs as? T, let rhs = rhs as? T else { return false }
    return isFunction(T.self) && sameRepresentation(lhs, rhs)
}

private func compareEnumPayload<T>(_ lhs: Any, _ rhs: Any, type: T.Type, firstInputComparison: Bool) -> Bool? {
    guard let lhs = lhs as? T, let rhs = rhs as? T, !(lhs is any Equatable), hasFunctionPayload(lhs) else { return nil }
    if sameRepresentation(lhs, rhs) { return true }
    return firstInputComparison ? false : nil
}

internal func equalEnvironmentValue<Value>(_ lhs: Value, _ rhs: Value, structural: Bool = false) -> Bool {
    if isFunction(Value.self) || (!(lhs is any Equatable) && hasFunctionPayload(lhs)) {
        if sameRepresentation(lhs, rhs) { return true }
    }
    return equal(lhs, rhs, structural: structural)
}

private func equal(_ lhs: Any, _ rhs: Any, structural: Bool = false, firstComparison: FirstComparison = .none) -> Bool {
    let dynamicType = type(of: lhs)
    guard dynamicType == type(of: rhs) else { return false }
    if let lhs = lhs as? Any.Type, let rhs = rhs as? Any.Type { return lhs == rhs }
    if let lhs = lhs as? AnyKeyPath, let rhs = rhs as? AnyKeyPath { return lhs == rhs }
    if let lhs = lhs as? WeakNode, let rhs = rhs as? WeakNode { return lhs.value === rhs.value }
    if firstComparison == .input, let assignment = lhs as? any InitialInputRefresh,
       assignment.requiresInitialRefresh { return false }
    // Rectangle-backed paths compare their compact value on the first update as well.
    if let lhs = lhs as? Path, let rhs = rhs as? Path,
       lhs.representation == .rectangle, rhs.representation == .rectangle {
        return lhs == rhs
    }
    if let lhs = lhs as? NavigationPath, let rhs = rhs as? NavigationPath { return lhs == rhs }
    if let lhs = lhs as? Color, let rhs = rhs as? Color {
        if let left = lhs.color, let right = rhs.color { return left.isEqual(right) }
        return lhs.color == nil && rhs.color == nil
    }
    if let lhs = lhs as? any MountProperty { return lhs.sameInput(as: rhs) }
    if let lhs = lhs as? any ExternalMountProperty { return lhs.sameInput(as: rhs) }
    var semanticEqual = false
    // The first comparison of Equatable view inputs compares their fields, including
    // dynamic properties by their inputs rather than the identity of their storage.
    if let comparable = lhs as? any Equatable, !(firstComparison == .input && lhs is any View) {
        func compare<T: Equatable>(_ lhs: T) -> Bool {
            guard let rhs = rhs as? T else { return false }
            return lhs == rhs
        }
        semanticEqual = compare(comparable)
        if !structural || !semanticEqual { return semanticEqual }
        // Reference-backed Equatable values compare their representation once, then their equality.
        if let same = compareReferenceBacked(lhs, rhs, type: dynamicType, firstComparison: firstComparison) { return same }
        if lhs is any BinaryInteger || lhs is any BinaryFloatingPoint || lhs is Bool {
            return true
        }
    }
    let style = UnicodeScalar(Int(reflectionStyle(lhs)))
    switch style {
    case "c": return (lhs as AnyObject) === (rhs as AnyObject)
    case "e":
        guard let a = reflectionEnumCase(lhs), let b = reflectionEnumCase(rhs),
              String(validatingCString: a) == String(validatingCString: b) else { return false }
        if let same = compareEnumPayload(lhs, rhs, type: dynamicType, firstInputComparison: firstComparison != .none) { return same }
    case "s", "t": break
    default: return semanticEqual || equalFunction(lhs, rhs, type: dynamicType)
    }
    let count = reflectionCount(lhs, type: dynamicType)
    guard count == reflectionCount(rhs, type: type(of: rhs)) else { return false }
    guard let functions = style == "s" || style == "t" ? functionFields(lhs, rhs, type: dynamicType, firstInputComparison: firstComparison != .none) : [:] else { return false }
    for index in 0..<count {
        if let same = functions[index] {
            guard same else { return false }
            continue
        }
        let a = storedChild(lhs, at: index), b = storedChild(rhs, at: index)
        guard a.label == b.label, equal(a.value, b.value, structural: structural, firstComparison: firstComparison) else { return false }
    }
    return true
}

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
        active.withValue(Scope(node: node, deferredOwner: deferredOwner.value), body)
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

private func containsEnvironmentFields<V>(_ value: V) -> Bool {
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
            guard node != nil else { return [ViewNode]() }
            let changed = !equal(storedValue, value, structural: !hasCompared, firstComparison: hasCompared ? .none : .state)
            hasCompared = true
            storedValue = value
            guard changed else { return [ViewNode]() }
            readers = readers.filter { $0.value.value != nil }
            return readers.values.compactMap { $0.value }
        }
        for reader in targets { reader.inputChanged() }
    }

    @MainActor func attach(to node: ViewNode) {
        lock.withLock { self.node = node }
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

@MainActor internal final class ViewNode {
    var states: [[Int]: Any] = [:]
    var externalProperties: [[Int]: Any] = [:]
    var environments: [[Int]: Any] = [:]
    var refreshedConstants: Set<[Int]> = []
    var constantRangeData: Any?
    var dirty = true
    var needsInstallationRefresh = false
    weak var engine: ViewEngine?
    var previous: (any View)?
    var inputRevision = -1
    var hasComparedInputs = false
    var bodyRevision = -1
    var body: (any View)?
    var children: [AnyHashable: ViewNode] = [:]
    var visited: Set<AnyHashable> = []
    private var visitOrder: [AnyHashable] = []
    private var mountedOrder: [AnyHashable] = []
    var updateValue: Any?
    var resolvedModifier: Any?
    var removal: (() -> Void)?
    fileprivate var sheet: SheetMount?
    var preference: Any?
    fileprivate var childViews: [Child]?
    var geometry: CGRect?
    fileprivate var hostedSwitch: UISwitch?
    fileprivate var previousSwitchValue: Bool?
    // The engine's render that first drew the switch.
    fileprivate var switchMountRender: Int?
    fileprivate var switchHasChanged = false
    fileprivate var searchSession: SearchSession?
    fileprivate var listScroll: ListScrollContainer?
    fileprivate var listMeasuredSize: CGSize?
    fileprivate var listMeasuredFrame: CGRect?
    fileprivate var listRowVisible = false
    fileprivate var isAppearanceNode = false
    fileprivate var retiresToolbarLast = false
    fileprivate var keepsListConditionalSection = false
    fileprivate var barButton: BarButton?
    fileprivate var isHidden = false
    fileprivate var isImage = false
    var shapePathInput: (revision: Int, rect: CGRect, path: Path)?
    var environmentInput: EnvironmentValues?
    var environmentOutput: EnvironmentValues?
    var modifierContent: (any View)?
    var modifierContentRevision = -1
    lazy var modifierOwner = WeakNode(self)
    init(engine: ViewEngine?) { self.engine = engine }
    func changedInput(_ previous: Any, _ input: Any, revision: Int) -> Bool {
        guard inputRevision != revision else { return false }
        let changed = !equal(previous, input, structural: !(input is any Equatable) || !hasComparedInputs,
                             firstComparison: hasComparedInputs ? .none : .input)
        hasComparedInputs = true
        return changed
    }
    func finishEvaluation() {
        if needsInstallationRefresh {
            needsInstallationRefresh = false
            dirty = true
            engine?.invalidate()
        }
    }
    nonisolated func invalidateObservedProperty() {
        if Thread.isMainThread {
            MainActor.assumeIsolated {
                for storage in externalProperties.values {
                    (storage as? any ExternalMountStorage)?.observedChange()
                }
                needsInstallationRefresh = true
                inputChanged()
            }
        } else {
            RunLoop.main.perform { [weak self] in self?.invalidateObservedProperty() }
        }
    }
    // A change made off the main thread reaches the view before the task awaiting its maker resumes:
    // the main queue runs this block, and the update with it, ahead of that task.
    nonisolated func deliverExternalChange() {
        if Thread.isMainThread {
            inputChanged()
        } else {
            DispatchQueue.main.async { [weak self] in
                MainActor.assumeIsolated {
                    self?.inputChanged()
                    self?.engine?.host?.window?.layoutIfNeeded()
                }
            }
        }
    }
    // A change of state or of an observed value, as against the target's own reevaluations.
    nonisolated func inputChanged() {
        if Thread.isMainThread {
            MainActor.assumeIsolated { engine?.changePending = true }
            invalidate()
        } else {
            RunLoop.main.perform { [weak self] in
                MainActor.assumeIsolated { self?.inputChanged() }
            }
        }
    }
    nonisolated func invalidate() {
        if Thread.isMainThread {
            MainActor.assumeIsolated {
                dirty = true
                engine?.invalidate()
            }
        } else {
            RunLoop.main.perform { [weak self] in
                MainActor.assumeIsolated { self?.invalidate() }
            }
        }
    }
    func child(_ key: AnyHashable) -> ViewNode {
        if visited.insert(key).inserted { visitOrder.append(key) }
        if let child = children[key] { return child }
        let child = ViewNode(engine: engine)
        children[key] = child
        return child
    }
    fileprivate func refreshNavigationContent() {
        if previous != nil { dirty = true }
        else { for child in children.values { child.refreshNavigationContent() } }
    }
    // docs/spec/SwiftUI/Sheet.md, "Evaluations at installation".
    fileprivate func refreshInstalledContent() {
        if previous != nil { if !states.isEmpty { dirty = true } }
        else { for child in children.values { child.refreshInstalledContent() } }
    }
    fileprivate var navigationBodyRevision: Int {
        guard geometry == nil else { return -1 }
        return visited.reduce(previous == nil ? -1 : bodyRevision) { max($0, children[$1]?.navigationBodyRevision ?? -1) }
    }
    fileprivate func transferNavigationAppearance() -> [() -> Void] {
        var actions = orderedChildren.reversed().flatMap { $0.transferNavigationAppearance() }
        if isAppearanceNode {
            if let removal { actions.append(removal) }
            removal = nil
            updateValue = nil
        }
        return actions
    }
    func resetVisits() {
        visited.removeAll()
        visitOrder.removeAll()
    }
    var orderedChildren: [ViewNode] { mountedOrder.compactMap { children[$0] } }
    func finishVisits() {
        for key in mountedOrder.reversed() where !visited.contains(key) {
            if keepsListConditionalSection {
                children[key]?.leaveListViewport()
            } else {
                children[key]?.retire()
            }
        }
        if !keepsListConditionalSection {
            children = children.filter { visited.contains($0.key) }
        }
        mountedOrder = visitOrder
    }
    fileprivate func leaveListViewport() {
        for child in orderedChildren.reversed() { child.leaveListViewport() }
        if isAppearanceNode {
            if let removal { engine?.enqueueRemoval(removal) }
            removal = nil
            updateValue = nil
        }
    }
    func retire() {
        let children = retiresToolbarLast ? orderedChildren : Array(orderedChildren.reversed())
        for child in children { child.retire() }
        if let removal { engine?.enqueueRemoval(removal) }
        removal = nil
    }
}

private struct ErasedChildIdentity: Hashable {
    let branch: Int?
    let type: ObjectIdentifier
}

fileprivate struct Child {
    let key: AnyHashable
    let view: any View
}

@MainActor private protocol ContainerView {
    func children() -> [Child]
    func children(in node: ViewNode) -> [Child]
    var discoversChildrenBeforeLayout: Bool { get }
    var deferredClosureOwner: ViewNode? { get }
}

private extension ContainerView {
    var discoversChildrenBeforeLayout: Bool { false }
    var deferredClosureOwner: ViewNode? { nil }
    func children(in node: ViewNode) -> [Child] { children() }
}

extension AnyView: ContainerView {
    @MainActor fileprivate func children() -> [Child] {
        [Child(key: ErasedChildIdentity(branch: branch, type: ObjectIdentifier(type(of: value))), view: value)]
    }
}
extension Group: ContainerView where Content: View {
    @MainActor fileprivate func children() -> [Child] { [Child(key: 0, view: content)] }
}
extension TupleView: ContainerView {
    @MainActor fileprivate func children() -> [Child] {
        Mirror(reflecting: value).children.enumerated().compactMap { index, child in
            (child.value as? any View).map { Child(key: index, view: $0) }
        }
    }
}
extension Optional: ContainerView where Wrapped: View {
    @MainActor fileprivate func children() -> [Child] {
        map { [Child(key: 0, view: $0)] } ?? []
    }
}
extension ForEach: ContainerView where Content: View {
    @MainActor fileprivate func children() -> [Child] {
        data.map { element in Child(key: element[keyPath: id], view: content(element)) }
    }
    @MainActor fileprivate func children(in node: ViewNode) -> [Child] {
        guard constantRange else { return children() }
        if node.constantRangeData == nil { node.constantRangeData = data }
        let original = node.constantRangeData as! Data
        return original.map { element in Child(key: element[keyPath: id], view: content(element)) }
    }
    @MainActor fileprivate var discoversChildrenBeforeLayout: Bool { true }
    @MainActor fileprivate var deferredClosureOwner: ViewNode? { closureOwner?.value }
}

@MainActor private protocol ListSectionView {}
extension Section: ListSectionView {}

@MainActor private protocol ListConditionalSection {}
extension Optional: ListConditionalSection where Wrapped: ListSectionView {}

@MainActor private protocol SingleListRow {}
extension Color: SingleListRow {}
extension NavigationLink: SingleListRow {}
extension Text: SingleListRow {}
extension Rectangle: SingleListRow {}
extension Image: SingleListRow {}
extension Spacer: SingleListRow {}
extension Divider: SingleListRow {}
extension HStack: SingleListRow {}
extension VStack: SingleListRow {}
extension ZStack: SingleListRow {}
extension GeometryReader: SingleListRow {}

@MainActor private protocol ListRowWrapper {
    associatedtype WrappedRow: View
    static var wrapsSingleRow: Bool { get }
}

private extension ListRowWrapper {
    static var wrapsSingleRow: Bool { singleListRowType(WrappedRow.self) }
}

extension PreferenceView: ListRowWrapper { fileprivate typealias WrappedRow = Content }
extension PreferenceObserver: ListRowWrapper { fileprivate typealias WrappedRow = Content }
extension EnvironmentView: ListRowWrapper { fileprivate typealias WrappedRow = Content }
extension EnvironmentValueView: ListRowWrapper { fileprivate typealias WrappedRow = Content }
extension LayoutModifierView: ListRowWrapper { fileprivate typealias WrappedRow = Content }
extension LayeredLayoutView: ListRowWrapper { fileprivate typealias WrappedRow = Content }
extension StyleLayoutView: ListRowWrapper { fileprivate typealias WrappedRow = Content }
extension AppearanceView: ListRowWrapper { fileprivate typealias WrappedRow = Content }
extension ChangeView: ListRowWrapper { fileprivate typealias WrappedRow = Content }
extension ReceiveView: ListRowWrapper { fileprivate typealias WrappedRow = Content }
extension TapLayoutView: ListRowWrapper { fileprivate typealias WrappedRow = Content }
extension BlurLayoutView: ListRowWrapper { fileprivate typealias WrappedRow = Content }

@MainActor private func singleListRow<V: View>(_ view: V) -> Bool {
    singleListRowType(V.self)
}

@MainActor private func singleListRowType<V: View>(_ type: V.Type) -> Bool {
    if type is any SingleListRow.Type { return true }
    if let wrapper = type as? any ListRowWrapper.Type { return wrapper.wrapsSingleRow }
    if V.Body.self == Never.self { return false }
    return singleListRowType(V.Body.self)
}

extension ForEach: InitialInputRefresh {
    fileprivate var requiresInitialRefresh: Bool { true }
}

internal nonisolated struct IdentityView<Content: View, ID: Hashable>: View, ContainerView {
    let content: Content
    let id: ID
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func children() -> [Child] { [Child(key: id, view: content)] }
}

private struct PreferenceValue {
    var value: Any
    var individualValues: [Any]? = nil
    let defaultValue: () -> Any
    let reduce: (Any, Any) -> Any
}
private typealias Preferences = [ObjectIdentifier: PreferenceValue]

/// The default distances a view with text asks of its vertical neighbors.
private struct TextSpacing {
    // Between two texts. A row that holds anything but texts and spacers is not one and has none.
    let leading: CGFloat?
    let above: CGFloat
    let below: CGFloat

    /// A horizontal stack takes the widest distances of the texts in it (SwiftUI/SystemFont default_spacing_*).
    init?(row texts: [TextSpacing], onlyTexts: Bool) {
        guard let above = texts.map(\.above).max(), let below = texts.map(\.below).max() else { return nil }
        (leading, self.above, self.below) = (onlyTexts ? texts.compactMap(\.leading).max() : nil, above, below)
    }

    init(font: UIFont, scale: CGFloat) {
        leading = font.leading
        let lineHeight = (font.lineHeight * scale).rounded(.up) / scale
        // Text memo L9: the mixed-neighbor baseline distance scales with the point size.
        below = font.pointSize * (3731 + 2.0 / 3) / 2048 - lineHeight
        above = below - (font.ascender - font.capHeight)
    }
}

// What a bar reads to pad a button through the views and modifiers around it.
private struct BarButton {
    var isText: Bool
    var isImage: Bool
}

@MainActor private struct ViewLayout {
    var barButton: BarButton?
    // A bar reads it through the views and modifiers around the hidden view.
    var isHidden = false
    var isImage = false
    var count = 0
    var options: [PickerOption] = []
    var isModifierOutput = false
    var isScrollingList = false
    var sizing: ((CGSize) -> CGSize)? = nil
    var members: [ViewLayout]? = nil
    var listEntries: [ListEntry]? = nil
    var rowIdentity: ObjectIdentifier? = nil
    var deferredRow: ListDeferredRow? = nil
    var spacer = false
    var zeroSpacingEdges: Edge.Set = []
    var textSpacing: TextSpacing? = nil
    var hitShape: ((CGRect) -> Path)? = nil
    var hitEvenOdd = false
    func size(_ offer: CGSize) -> CGSize {
        if let sizing { return sizing(offer) }
        if count == 0 { return .zero }
        return CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height))
    }
    var rows: [ListEntry] { listEntries ?? (members?.flatMap(\.rows) ?? (count == 0 ? [] : [.row(self)])) }
    var measurementCount: Int { measuredLeaves ?? count }
    var minimumHeight: CGFloat { minimum ?? CGFloat(max(0, measurementCount - 1)) * 8 }
    var idealHeight: CGFloat { ideal ?? CGFloat(max(1, measurementCount)) * 10 + minimumHeight }
    var measuredLeaves: Int? = nil
    var minimum: CGFloat? = nil
    var ideal: CGFloat? = nil
    /// Draws in a rect. The second argument is the proposal the rect answers, which a stack
    /// keeps across the axis when a rigid child makes it larger than that proposal.
    var draw: @MainActor (CGRect, CGSize) -> Preferences = { _, _ in [:] }
    var finish: @MainActor (Preferences) -> Preferences = { $0 }

    func render(in rect: CGRect, proposal: CGSize? = nil) -> Preferences {
        finish(draw(rect, proposal ?? rect.size))
    }
}

private func merge(_ target: inout Preferences, _ source: Preferences) {
    for (key, value) in source {
        if var old = target[key] {
            old.value = old.reduce(old.value, value.value)
            old.individualValues = nil
            target[key] = old
        } else {
            var aggregated = value
            aggregated.individualValues = nil
            target[key] = aggregated
        }
    }
}

@MainActor private protocol LayoutView {
    func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout
}
extension _ViewModifier_Content: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let modifier = owner.value!
        let child = engine.build(modifier.modifierContent!, node: node.child(0), environment: environment,
                                 revision: modifier.modifierContentRevision)
        return ViewLayout(count: child.isModifierOutput ? child.count : (child.count == 0 ? 0 : 1), isScrollingList: child.isScrollingList, sizing: child.sizing, measuredLeaves: child.measurementCount, minimum: child.minimumHeight, ideal: child.idealHeight,
                          draw: { child.render(in: $0, proposal: $1) })
    }
}

extension ModifiedContent: LayoutView where Content: View, Modifier: ViewModifier {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if let environmental = modifier as? any EnvironmentalModifier {
            func resolve<M: EnvironmentalModifier>(_ value: M) -> ViewLayout {
                let previous = node.updateValue as? M
                if previous == nil || !equal(previous!, value, structural: true) ||
                    node.environmentInput.map({ !$0.sameAssignments(as: environment, structural: false) }) != false {
                    node.updateValue = value
                    node.environmentInput = environment
                    node.resolvedModifier = value.resolve(in: environment)
                    node.bodyRevision = engine.nextRevision()
                    if previous == nil && engine.isRendering {
                        engine.enqueueUpdate {
                            let refreshed = value.resolve(in: environment)
                            if !equal(node.resolvedModifier!, refreshed, structural: true) {
                                node.resolvedModifier = refreshed
                                node.bodyRevision = engine.nextRevision()
                                engine.invalidate()
                            }
                        }
                    }
                }
                if node.inputRevision != revision {
                    node.inputRevision = revision
                    node.bodyRevision = engine.nextRevision()
                }
                return engine.build(ModifiedContent<Content, M.ResolvedModifier>(content: content, modifier: node.resolvedModifier as! M.ResolvedModifier), node: node.child(0), environment: environment, revision: node.bodyRevision)
            }
            return resolve(environmental)
        }
        // A modifier whose body is the content placeholder has no separate body to evaluate.
        if Modifier.Body.self == Modifier.Content.self {
            return engine.build(content, node: node.child(0), environment: environment, revision: revision)
        }
        let mounted = engine.prepare(modifier, node: node, environment: environment, inputChanged: node.inputRevision >= 0 && node.inputRevision != revision)
        node.modifierContent = content
        node.modifierContentRevision = revision
        let previous = node.previous as? Self
        let changed = previous.map { node.changedInput($0.modifier, modifier, revision: revision) } ?? true
        if node.dirty || changed {
            node.dirty = false
            node.bodyRevision = engine.nextRevision()
            node.body = EvaluationContext.evaluate(on: node) {
                engine.updated(mounted, initial: previous == nil).body(content: _ViewModifier_Content<Modifier>(owner: node.modifierOwner))
            }
            node.finishEvaluation()
        }
        node.previous = self
        node.inputRevision = revision
        var layout = engine.build(node.body!, node: node.child(0), environment: environment, revision: node.bodyRevision)
        // A wrapper returning only the content group exposes its members to the outer layout.
        // Within a wrapper containing siblings, the placeholder occupies a single slot.
        if layout.count == 1 { layout.count = layout.measurementCount }
        layout.isModifierOutput = true
        return layout
    }
}

private protocol InitialInputRefresh {
    var requiresInitialRefresh: Bool { get }
}

extension Image: InitialInputRefresh {
    fileprivate var requiresInitialRefresh: Bool { true }
}

extension Text: InitialInputRefresh {
    fileprivate var requiresInitialRefresh: Bool { true }
}

internal nonisolated struct EnvironmentValueView<Content: View, Value>: View, LayoutView, InitialInputRefresh {
    let content: Content
    let keyPath: WritableKeyPath<EnvironmentValues, Value>
    let value: Value
    fileprivate var requiresInitialRefresh: Bool { containsEnvironmentFields(content) }
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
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
    fileprivate var requiresInitialRefresh: Bool { containsEnvironmentFields(content) }
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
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
internal nonisolated struct PreferenceView<Content: View, Key: PreferenceKey>: View, LayoutView {
    let content: Content
    let value: Key.Value
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        let finish = result.finish
        let count = max(1, result.count)
        result.finish = { preferences in
            var preferences = finish(preferences)
            var combined = value
            for _ in 1..<count { Key.reduce(value: &combined, nextValue: { value }) }
            let members = count > 1 ? Array(repeating: value as Any, count: count) : nil
            preferences[ObjectIdentifier(Key.self)] = PreferenceValue(value: combined, individualValues: members, defaultValue: { Key.defaultValue }) { lhs, rhs in
                var lhs = lhs as! Key.Value
                Key.reduce(value: &lhs, nextValue: { rhs as! Key.Value })
                return lhs
            }
            return preferences
        }
        return result
    }
}
internal nonisolated struct PreferenceObserver<Content: View, Key: PreferenceKey>: View, LayoutView where Key.Value: Equatable {
    let content: Content
    let action: (Key.Value) -> Void
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        let finish = result.finish
        result.finish = { preferences in
            let preferences = finish(preferences)
            let values: [Key.Value]
            if let preference = preferences[ObjectIdentifier(Key.self)] {
                values = preference.individualValues?.map { $0 as! Key.Value } ?? [preference.value as! Key.Value]
            } else {
                values = [Key.defaultValue]
            }
            let previous = node.preference as? [Key.Value] ?? []
            node.preference = values
            for (index, value) in values.enumerated() {
                if index >= previous.count || previous[index] != value {
                    engine.enqueuePreference { action(value) }
                }
            }
            return preferences
        }
        return result
    }
}
extension GeometryReader: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let owner = closureOwner?.value
        return ViewLayout(count: 1, draw: { rect, _ in
            let insets = engine.geometryInsets(for: rect, environment: environment)
            if node.dirty || node.geometry != rect || node.updateValue as? EdgeInsets != insets || node.body == nil || node.inputRevision != revision {
                node.dirty = false
                node.inputRevision = revision
                node.bodyRevision = engine.nextRevision()
                node.geometry = rect
                node.updateValue = insets
                node.body = EvaluationContext.deferredOwner.withValue(owner) {
                    EvaluationContext.evaluate(on: node) { content(GeometryProxy(rect: rect, safeAreaInsets: insets)) }
                }
            }
            return EvaluationContext.overlaysContent.withValue(true) {
                let child = engine.build(node.body!, node: node.child(0), environment: environment, revision: node.bodyRevision)
                return child.render(in: placed(child.size(rect.size), in: rect, alignment: .topLeading, environment: environment))
            }
        })
    }
}

// Internal Swift ABI entry point defined in QuartzCore/CALayer.swift.
@_silgen_name("_NashiSetLayerGaussianBlur")
private func nashiSetLayerGaussianBlur(_ layer: CALayer, _ radius: CGFloat, _ opaque: Bool)

@_silgen_name("_NashiSetLayerClipPath")
private func nashiSetLayerClipPath(_ layer: CALayer, _ path: CGPath)

// The safe area of hosted content: the container's, and the keyboard's while it is up.
private struct SafeArea {
    let frame: CGRect
    let container: UIEdgeInsets
    let keyboard: CGFloat

    // Content that ends at or above the keyboard is inset by it; content that reaches
    // past its top has ignored it.
    func insets(endingAt maxY: CGFloat) -> UIEdgeInsets {
        var insets = container
        if keyboard > container.bottom && maxY <= frame.maxY - keyboard { insets.bottom = keyboard }
        return insets
    }
}

@MainActor internal final class ViewEngine {
    weak var host: HostingView?
    weak var controller: UIViewController?
    fileprivate var navigationMount: NavigationMount?
    fileprivate var navigationScreen: NavigationScreen?
    fileprivate var navigationRegion: NavigationRegion?
    lazy var root = ViewNode(engine: self)
    private var revision = 0
    private var colorLayers: [CALayer] = []
    private var indicatorViews: [IndicatorContainer] = []
    fileprivate var listContainers: [UIView] = []
    /// Tells the list drawn under `point` of the window of a touch; its rows are drawn outside its scroll view.
    fileprivate func touchList(at point: CGPoint) {
        for container in listContainers {
            for case let list as ListScrollContainer in container.subviews { list.touched(at: point) }
        }
    }
    fileprivate var isBuildingList = false
    fileprivate var isDiscoveringListRows = false
    fileprivate var isMeasuringListRow = false
    fileprivate var recordRowTextFrame: ((CGRect) -> Void)?
    private var drawingDestinationRevision = 0
    fileprivate var drawingView: UIView? {
        didSet {
            if oldValue !== drawingView { drawingDestinationRevision &+= 1 }
        }
    }
    fileprivate struct HitMask {
        let rect: CGRect
        let path: Path
        let evenOdd: Bool
        func contains(_ point: CGPoint) -> Bool {
            rect.contains(point) && path.containsForHitTesting(
                CGPoint(x: point.x - rect.minX, y: point.y - rect.minY),
                evenOdd: evenOdd)
        }
    }
    private var formViews: [UIView] = []
    fileprivate var dragRegions: [FormDragRegion] = []
    fileprivate struct TapRegion {
        let node: ObjectIdentifier
        let rect: CGRect
        let count: Int
        let action: TapAction
        var masks: [HitMask] = []
        func contains(_ point: CGPoint) -> Bool {
            rect.contains(point) && masks.allSatisfy { $0.contains(point) }
        }
    }
    fileprivate var tapRegions: [TapRegion] = []
    fileprivate var searchInputRegions: [NavigationSearchRegion] = []
    var rootRevision = 0
    var refreshRoot: (() -> Void)?
    func nextRevision() -> Int { revision += 1; return revision }
    private var layoutScheduled = false
    private var rendering = false
    private var hasRendered = false
    fileprivate private(set) var renderCount = 0
    private var renderRequested = false
    private var requestedFrame: CGRect?
    // Whether state or the environment changed since the last pass, and before the pass under way.
    fileprivate var changePending = false
    private(set) var passFollowsChange = false
    private var preferenceActions: [() -> Void] = []
    private var updateActions: [() -> Void] = []
    private var listUpdateActions: [() -> Void] = []
    private var removalActions: [() -> Void] = []
    private var deliveryActions: [() -> Void] = []
    private var isMeasuringNavigationTransition = false
    fileprivate var isRendering: Bool { rendering && !isMeasuringListRow && !isMeasuringNavigationTransition }
    fileprivate var updatePosition: Int { updateActions.count }
    fileprivate func takeUpdates(from position: Int) -> [() -> Void] {
        let actions = Array(updateActions[position...])
        updateActions.removeSubrange(position...)
        return actions
    }
    fileprivate func appendUpdates(_ actions: [() -> Void]) { updateActions.append(contentsOf: actions) }
    fileprivate var removalPosition: Int { removalActions.count }
    fileprivate func takeRemovals(from position: Int) -> [() -> Void] {
        let actions = Array(removalActions[position...])
        removalActions.removeSubrange(position...)
        return actions
    }
    fileprivate func appendRemovals(_ actions: [() -> Void]) { removalActions.append(contentsOf: actions) }
    fileprivate func appendListUpdates(_ actions: [() -> Void]) { listUpdateActions.append(contentsOf: actions) }
    func enqueueUpdate(_ action: @escaping () -> Void) { updateActions.append(action) }
    func enqueueRemoval(_ action: @escaping () -> Void) { removalActions.append(action) }
    func enqueueDelivery(_ action: @escaping () -> Void) { deliveryActions.append(action) }

    fileprivate func measureDepartingToolbar(_ measure: () -> Void) {
        let previous = isMeasuringNavigationTransition
        isMeasuringNavigationTransition = true
        defer { isMeasuringNavigationTransition = previous }
        measure()
    }

    fileprivate func measureUnpresentedScreen(_ render: () -> Preferences) -> Preferences {
        let position = preferenceActions.count
        let preferences = render()
        preferenceActions.removeSubrange(position...)
        return preferences
    }

    func enqueuePreference(_ action: @escaping () -> Void) { preferenceActions.append(action) }

    func invalidate() {
        if rendering { renderRequested = true }
        host?.setNeedsLayout()
        guard !layoutScheduled else { return }
        layoutScheduled = true
        RunLoop.main.perform { [weak self] in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.layoutScheduled = false
                self.host?.window?.layoutIfNeeded()
            }
        }
    }
    func sizeThatFits(_ view: any View, proposal: CGSize) -> CGSize {
        defer { finish(root, measuring: true) }
        let layout = EvaluationContext.atRoot { build(view, node: root, environment: rootEnvironment(), revision: rootRevision) }
        let insets = host?.safeAreaInsets ?? .zero
        let horizontal = insets.left + insets.right
        let vertical = insets.top + insets.bottom
        func contentProposal(_ dimension: CGFloat, inset: CGFloat) -> CGFloat {
            if !dimension.isFinite || dimension == .greatestFiniteMagnitude { return dimension }
            return max(0, dimension - inset)
        }
        if layout.sizing != nil {
            let size = layout.size(CGSize(width: proposal.width.isFinite ? contentProposal(proposal.width, inset: horizontal) : CGFloat.nan, height: proposal.height.isFinite ? contentProposal(proposal.height, inset: vertical) : CGFloat.nan))
            let scale = UIScreen.main.scale
            return CGSize(width: ((size.width + horizontal) * scale).rounded(.up) / scale,
                          height: ((size.height + vertical) * scale).rounded(.up) / scale)
        }
        let count = max(1, layout.measurementCount)
        let spacing = layout.minimumHeight
        func fitted(_ dimension: CGFloat, ideal: CGFloat, minimum: CGFloat = 0) -> CGFloat {
            if dimension.isNaN || dimension == .infinity || dimension == .greatestFiniteMagnitude { return ideal }
            return max(minimum, dimension)
        }
        let height = fitted(contentProposal(proposal.height, inset: vertical), ideal: layout.idealHeight, minimum: spacing)
        // Distribute the remaining space among the remaining children in order.
        var remaining = height - spacing
        var total: CGFloat = 0
        for index in 0..<count {
            let childHeight = remaining / CGFloat(count - index)
            remaining -= childHeight
            total += childHeight
            if index + 1 < count { total += spacing / CGFloat(count - 1) }
        }
        let pixel = 1 / UIScreen.main.scale
        func aligned(_ dimension: CGFloat) -> CGFloat {
            dimension <= .greatestFiniteMagnitude * pixel ? (dimension / pixel).rounded(.up) * pixel : dimension
        }
        return CGSize(width: aligned(fitted(contentProposal(proposal.width, inset: horizontal), ideal: 10) + horizontal), height: aligned(total + vertical))
    }

    // The height of `frame`, in window coordinates, that the keyboard covers.
    func keyboardOverlap(_ frame: CGRect) -> CGFloat {
        guard nashiKeyboardIsUp(), let window = host?.window else { return 0 }
        let top = nashiKeyboardFrame().minY - window.frame.minY
        return max(0, min(frame.height, frame.maxY - top))
    }

    fileprivate func safeArea(of host: UIView) -> SafeArea {
        let device = detachedSheetInsets ?? host.safeAreaInsets
        let frame = navigationRegion?.frame ?? host.convert(host.bounds, to: host.window)
        var container = navigationRegion?.insets ?? device
        var keyboard = keyboardOverlap(frame)
        // A navigation region already ends above the keyboard, unless it ignores it.
        if let region = navigationRegion, keyboard > device.bottom {
            if region.insets.bottom >= keyboard {
                keyboard = region.insets.bottom
                container.bottom = device.bottom
            } else {
                keyboard = 0
            }
        }
        return SafeArea(frame: frame, container: container, keyboard: keyboard)
    }

    // GeometryProxy memo: a measured container inherits the margins of the
    // safe region along the edges it meets. Content inside the region has none.
    fileprivate func geometryInsets(for rect: CGRect, environment: EnvironmentValues) -> EdgeInsets {
        guard let host else { return EdgeInsets() }
        let area = safeArea(of: host)
        let frame = area.frame
        let insets = area.insets(endingAt: rect.maxY)
        let top = rect.minY == frame.minY + insets.top ? insets.top : 0
        let bottom = rect.maxY == frame.maxY - insets.bottom ? insets.bottom : 0
        let left = rect.minX == frame.minX + insets.left ? insets.left : 0
        let right = rect.maxX == frame.maxX - insets.right ? insets.right : 0
        return EdgeInsets(top: top, leading: environment.layoutDirection == .rightToLeft ? right : left,
                          bottom: bottom, trailing: environment.layoutDirection == .rightToLeft ? left : right)
    }

    fileprivate var inheritedEnvironment: EnvironmentValues?
    fileprivate var detachedSheetInsets: UIEdgeInsets?
    // Set until the turn after the host's content is installed.
    private var holdsAccessibilityWrites = true
    private var releaseScheduled = false
    fileprivate func holdAccessibilityWrites() {
        guard nashiAccessibilityClientArrived() else { return }
        holdsAccessibilityWrites = true
        invalidate()
    }
    private func releaseAccessibilityWrites() {
        guard nashiAccessibilityClientArrived(), holdsAccessibilityWrites, !releaseScheduled, host?.window != nil else { return }
        releaseScheduled = true
        RunLoop.main.perform { [weak self] in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.releaseScheduled = false
                self.holdsAccessibilityWrites = false
                self.invalidate()
            }
        }
    }
    // Content that is already installed takes the client's value at once.
    fileprivate func accessibilityClientDidArrive() {
        holdsAccessibilityWrites = false
        changePending = true
        invalidate()
    }
    func rootEnvironment(mounted: Bool = false) -> EnvironmentValues {
        if var environment = inheritedEnvironment {
            environment.servesAccessibilityClient = nashiAccessibilityClientArrived()
            environment.holdsAccessibilityWrites = nashiAccessibilityClientArrived() && holdsAccessibilityWrites
            return environment
        }
        var environment = EnvironmentValues()
        environment.servesAccessibilityClient = nashiAccessibilityClientArrived()
        environment.holdsAccessibilityWrites = nashiAccessibilityClientArrived() && holdsAccessibilityWrites
        if let host, nashiHasDarkStyle(host) { environment.colorScheme = .dark }
        if mounted || host?.window != nil { environment.locale = .current }
        return environment
    }

    func render(_ view: any View, in rect: CGRect) {
        if rendering {
            renderRequested = true
            requestedFrame = rect
            return
        }
        rendering = true
        renderCount += 1
        defer { rendering = false; hasRendered = true }
        var currentView = view
        var currentFrame = rect
        // A target safety measure, not an oracle limit (ViewCore F2): a loop that does not
        // rest gives up the turn and goes on in a later one.
        let passBudget = 1 << 16
        var passes = 0
        repeat {
            passes += 1
            renderRequested = false
            requestedFrame = nil
            passFollowsChange = changePending
            changePending = false
            if let refreshRoot {
                refreshRoot()
                currentView = host?.root ?? currentView
            }
            for layer in colorLayers { layer.removeFromSuperlayer() }
            colorLayers.removeAll()
            for view in indicatorViews { view.stop(); view.removeFromSuperview() }
            indicatorViews.removeAll()
            for container in listContainers { container.removeFromSuperview() }
            listContainers.removeAll()
            for view in formViews { view.removeFromSuperview() }
            formViews.removeAll()
            tapRegions.removeAll()
            searchInputRegions.removeAll()
            dragRegions.removeAll()
            _ = EvaluationContext.atRoot {
                let environment = rootEnvironment()
                let layout = build(currentView, node: root, environment: environment, revision: rootRevision)
                return layout.render(in: placed(layout.size(currentFrame.size), in: currentFrame, alignment: .center, environment: environment))
            }
            finish(root)
            let actions = preferenceActions
            preferenceActions.removeAll()
            for action in actions { action() }
            let updates = updateActions
            updateActions.removeAll()
            for action in updates { action() }
            let listUpdates = listUpdateActions
            listUpdateActions.removeAll()
            for action in listUpdates { action() }
            let removals = removalActions
            removalActions.removeAll()
            for action in removals { action() }
            let deliveries = deliveryActions
            deliveryActions.removeAll()
            for action in deliveries { action() }
            if !deliveryActions.isEmpty { renderRequested = true }
            if renderRequested {
                currentView = host?.root ?? currentView
                currentFrame = requestedFrame ?? currentFrame
            }
        } while renderRequested && passes < passBudget
        passFollowsChange = false
        if renderRequested { invalidate() }
        releaseAccessibilityWrites()
    }

    private func finish(_ node: ViewNode, measuring: Bool = false) {
        // A measurement never runs the geometry content closure and cannot retire its mounted children.
        if measuring && node.geometry != nil { return }
        node.finishVisits()
        for child in node.orderedChildren.reversed() { finish(child, measuring: measuring) }
    }

    fileprivate func build(_ view: any View, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var layout = buildContent(view, node: node, environment: environment, revision: revision)
        // A view around a single other view is the button or image that view is, and as hidden.
        if layout.barButton == nil, node.visited.count == 1, let child = node.children[node.visited.first!] {
            layout.barButton = child.barButton
            layout.isHidden = layout.isHidden || child.isHidden
            layout.isImage = layout.isImage || child.isImage
        }
        node.barButton = layout.barButton
        node.isHidden = layout.isHidden
        node.isImage = layout.isImage
        return layout
    }

    private func buildContent(_ view: any View, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        node.resetVisits()
        if let container = view as? any ContainerView {
            node.keepsListConditionalSection = isDiscoveringListRows && container is any ListConditionalSection
            if node.dirty || node.childViews == nil || node.inputRevision != revision {
                node.dirty = false
                node.inputRevision = revision
                node.bodyRevision = nextRevision()
                let initial = node.childViews == nil
                node.childViews = EvaluationContext.deferredOwner.withValue(container.deferredClosureOwner) {
                    EvaluationContext.evaluate(on: node) {
                        if initial && container.discoversChildrenBeforeLayout {
                            // A dynamically identified collection first discovers its child identities.
                            for child in container.children(in: node) { _ = node.child(child.key) }
                        }
                        return container.children(in: node)
                    }
                }
            }
            var siblingActions: [[() -> Void]] = []
            var siblingRemovals: [[() -> Void]] = []
            let coveredScreen = navigationScreen?.isVisible == false
            let children = node.childViews!.map { child in
                let position = updatePosition
                let removalStart = removalPosition
                let childNode = node.child(child.key)
                var layout: ViewLayout
                if isDiscoveringListRows, stackAxis.value == nil, !EvaluationContext.overlaysContent.value, singleListRow(child.view) {
                    let revision = node.bodyRevision
                    let deferred = ListDeferredRow(node: childNode) {
                        self.build(child.view, node: childNode, environment: environment, revision: revision)
                    }
                    layout = ViewLayout(count: 1, rowIdentity: ObjectIdentifier(childNode), deferredRow: deferred)
                } else {
                    layout = build(child.view, node: childNode, environment: environment, revision: node.bodyRevision)
                }
                if container.discoversChildrenBeforeLayout {
                    for index in layout.options.indices where layout.options[index].tag == nil {
                        layout.options[index].tag = child.key.base
                    }
                }
                siblingActions.append(takeUpdates(from: position))
                if coveredScreen { siblingRemovals.append(takeRemovals(from: removalStart)) }
                return layout
            }
            for actions in siblingActions.reversed() { appendUpdates(actions) }
            for actions in siblingRemovals.reversed() { appendRemovals(actions) }
            // ViewCore S1 and S3: the implicit vertical layout separates visible children by 8 points.
            let visible = children.filter { $0.count > 0 }
            let count = visible.reduce(0) { $0 + $1.count }
            let overlays = EvaluationContext.overlaysContent.value
            let gaps = CGFloat(max(0, visible.count - 1)) * 8
            let measuredLeaves = visible.reduce(0) { $0 + $1.measurementCount }
            let minimum = overlays ? visible.map(\.minimumHeight).max() ?? 0
                : visible.reduce(gaps) { $0 + $1.minimumHeight }
            let ideal = overlays ? visible.map(\.idealHeight).max() ?? 10
                : (visible.isEmpty ? 10 : visible.reduce(gaps) { $0 + $1.idealHeight })
            if visible.contains(where: { $0.sizing != nil }) {
                var layout = stackLayout(visible.flatMap { $0.members ?? [$0] }, axis: overlays ? nil : false, spacing: nil, alignment: .center, environment: environment)
                layout.isScrollingList = visible.count == 1 && visible[0].isScrollingList
                layout.members = visible.flatMap { $0.members ?? [$0] }
                if isBuildingList { layout.listEntries = visible.flatMap(\.rows) }
                layout.options = visible.flatMap(\.options)
                return layout
            }
            return ViewLayout(count: count, options: visible.flatMap(\.options), members: visible.flatMap { $0.members ?? [$0] }, listEntries: isBuildingList ? visible.flatMap(\.rows) : nil, measuredLeaves: measuredLeaves, minimum: minimum, ideal: ideal, draw: { rect, _ in
                if overlays {
                    var preferences: Preferences = [:]
                    for child in children { merge(&preferences, child.render(in: rect)) }
                    return preferences
                }
                var offset = rect.minY
                var preferences: Preferences = [:]
                let height = count > 0 ? max(0, rect.height - CGFloat(count - 1) * 8) / CGFloat(count) : 0
                for child in children {
                    let childHeight = child.count > 0 ? CGFloat(child.count) * height + CGFloat(child.count - 1) * 8 : 0
                    merge(&preferences, child.render(in: CGRect(x: rect.minX, y: offset, width: rect.width, height: childHeight)))
                    if child.count > 0 { offset += childHeight + 8 }
                }
                return preferences
            })
        }
        if view is EmptyView { return ViewLayout() }
        if let text = view as? Text {
            let content = text.resolvedContent(in: environment)
            let resolved = text.resolvedFont(in: environment)
            let color = environment.foregroundColor(own: text.foreground)
            return ViewLayout(count: 1, options: [PickerOption(title: content)], sizing: {
                Text.measure(content, font: resolved.font, face: resolved.face, proposal: $0,
                             alignment: environment.multilineTextAlignment, direction: environment.layoutDirection)
            }, rowIdentity: isBuildingList ? ObjectIdentifier(node) : nil, textSpacing: TextSpacing(font: resolved.font, scale: UIScreen.main.scale), draw: { rect, _ in
                guard !HiddenLayout.active, let host = self.host, let window = host.window else { return [:] }
                if environment.isButtonLabel { requireNoTint(environment) }
                if !content.isEmpty { self.recordRowTextFrame?(rect) }
                let visible = window.bounds.contains(rect) ? rect : rect.intersection(window.bounds)
                if let image = Text.image(content, font: resolved.font, face: resolved.face, rect: rect, visible: visible, color: color, environment: environment) {
                    self.drawImage(image, in: visible)
                }
                return [:]
            })
        }
        if let shape = view as? any Shape {
            var layout = shapeLayout(shape, engine: self, node: node, environment: environment, revision: revision, paint: foregroundPaint(environment), api: "Shape.body")
            layout.rowIdentity = isBuildingList ? ObjectIdentifier(node) : nil
            return layout
        }
        if let color = view as? Color {
            return ViewLayout(count: 1, rowIdentity: isBuildingList ? ObjectIdentifier(node) : nil, draw: { rect, _ in
                if !HiddenLayout.active, let host = self.host {
                    let layer: CALayer
                    if let resolved = color.color {
                        layer = CALayer()
                        layer.backgroundColor = environment.resolved(resolved).cgColor
                    } else {
                        layer = UnresolvedRedLayer()
                    }
                    let destination = self.drawingView ?? host
                    layer.frame = destination.convert(rect, from: host.window)
                    destination.layer.addSublayer(layer)
                    self.colorLayers.append(layer)
                }
                return [:]
            })
        }
        if let special = view as? any LayoutView {
            let discovering = isDiscoveringListRows
            if !(view is any ListSectionView) { isDiscoveringListRows = false }
            defer { isDiscoveringListRows = discovering }
            var layout = special.layout(engine: self, node: node, environment: environment, revision: revision)
            if isBuildingList && layout.members == nil && layout.listEntries == nil && layout.rowIdentity == nil {
                layout.rowIdentity = ObjectIdentifier(node)
            }
            return layout
        }
        return buildBody(view, node: node, environment: environment, revision: revision)
    }

    fileprivate func withOpacity(_ opacity: Double, _ draw: () -> Preferences) -> Preferences {
        let start = colorLayers.count, controlStart = formViews.count, indicatorStart = indicatorViews.count
        let preferences = draw()
        let alpha = Float(opacity.isNaN ? 0 : min(1, max(0, opacity)))
        for layer in colorLayers.dropFirst(start) { layer.opacity *= alpha }
        // Views fade through their containers, so a control keeps its own alpha.
        for view in formViews.dropFirst(controlStart) { view.alpha *= CGFloat(alpha) }
        for view in indicatorViews.dropFirst(indicatorStart) { view.alpha *= CGFloat(alpha) }
        return preferences
    }

    /// Places a UIKit control in a private container that covers its layout slot, `rect`.
    /// A control may reach beyond its slot's trailing and bottom edges by `overhang`.
    fileprivate func drawControl(_ control: UIView, in rect: CGRect, overhang: CGSize = .zero) {
        guard !HiddenLayout.active, let host else { return }
        // Layout D2: a view's corners are rounded to the nearest pixel.
        let scale = UIScreen.main.scale
        func pixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
        let minX = pixel(rect.minX), minY = pixel(rect.minY)
        let snapped = CGRect(x: minX, y: minY, width: pixel(rect.maxX) - minX, height: pixel(rect.maxY) - minY)
        let container = FormControlContainer(frame: host.convert(snapped, from: host.window))
        control.frame = CGRect(x: 0, y: 0, width: snapped.width + overhang.width, height: snapped.height + overhang.height)
        control.isUserInteractionEnabled = false
        container.isUserInteractionEnabled = false
        container.addSubview(control)
        host.addSubview(container)
        formViews.append(container)
    }

    fileprivate func drawColor(_ color: UIColor, in rect: CGRect) {
        guard !HiddenLayout.active, let host else { return }
        let layer = CALayer()
        layer.backgroundColor = color.cgColor
        let destination = drawingView ?? host
        layer.frame = destination.convert(rect, from: host.window)
        destination.layer.addSublayer(layer)
        colorLayers.append(layer)
    }
    fileprivate func withBlur(_ radius: CGFloat, opaque: Bool, in rect: CGRect, _ draw: () -> Preferences) -> Preferences {
        guard radius.isFinite, radius > 0, !rect.isEmpty, let host, !HiddenLayout.active else { return draw() }
        let destination = drawingView ?? host
        let destinationRevision = drawingDestinationRevision
        let hostSubviews = host.subviews.map(ObjectIdentifier.init)
        let destinationSubviews = destination.subviews.map(ObjectIdentifier.init)
        let start = colorLayers.count
        let preferences = draw()
        let layers = Array(colorLayers.dropFirst(start))
        let frame = destination.convert(rect, from: host.window)
        if destinationRevision != drawingDestinationRevision || hostSubviews != host.subviews.map(ObjectIdentifier.init)
            || destinationSubviews != destination.subviews.map(ObjectIdentifier.init)
            || layers.contains(where: { $0.superlayer !== destination.layer }) {
            // Preserve layout and report unsupported content when the hierarchy is rasterized.
            let marker = UnresolvedBlurLayer()
            marker.frame = frame
            destination.layer.insertSublayer(marker, at: 0)
            colorLayers.append(marker)
            return preferences
        }
        guard !layers.isEmpty else { return preferences }
        let group = CALayer()
        group.frame = frame
        for layer in layers {
            let local = layer.frame.offsetBy(dx: -frame.minX, dy: -frame.minY)
            group.addSublayer(layer)
            layer.frame = local
        }
        nashiSetLayerGaussianBlur(group, radius, opaque)
        destination.layer.addSublayer(group)
        colorLayers.replaceSubrange(start..., with: [group])
        return preferences
    }

    /// Paints a path whose coordinates start at `origin`, a point of the window.
    fileprivate func drawShape(_ path: Path, paint: ShapePaint, at origin: CGPoint) {
        guard let host else { return }
        // Layout D2: a view's corner is rounded to the nearest pixel.
        let scale = UIScreen.main.scale
        let x = (origin.x * scale).rounded() / scale, y = (origin.y * scale).rounded() / scale
        guard let edges = path.paintedEdges(paint.operation) else { return }
        // A rectangle's fill is a plain color layer, composited as a color view is.
        if case .fill(let style) = paint.operation, style.isAntialiased, let color = paint.color,
           let rect = path.soleRectangle {
            if !rect.isEmpty { drawColor(color, in: rect.offsetBy(dx: x, dy: y)) }
            return
        }
        var minX = x + edges.minX, minY = y + edges.minY, maxX = x + edges.maxX, maxY = y + edges.maxY
        // A region larger than the window is rasterized only where the window can show it.
        let window = host.window?.bounds ?? host.bounds
        if !(maxX - minX <= window.width && maxY - minY <= window.height) {
            (minX, minY) = (max(minX, window.minX), max(minY, window.minY))
            (maxX, maxY) = (min(maxX, window.maxX), min(maxY, window.maxY))
        }
        minX = (minX * scale).rounded(.down) / scale
        minY = (minY * scale).rounded(.down) / scale
        maxX = (maxX * scale).rounded(.up) / scale
        maxY = (maxY * scale).rounded(.up) / scale
        guard minX < maxX, minY < maxY else { return }
        let region = CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
        let layer: CALayer
        if let color = paint.color {
            guard let image = path.image(paint.operation, color: color.cgColor,
                                         region: region.offsetBy(dx: -x, dy: -y), scale: scale) else { return }
            layer = CALayer()
            layer.contents = image
            layer.contentsScale = scale
        } else {
            layer = UnresolvedRedLayer()
        }
        let destination = drawingView ?? host
        layer.frame = destination.convert(region, from: host.window)
        destination.layer.addSublayer(layer)
        colorLayers.append(layer)
    }

    fileprivate func drawImage(_ image: UIImage, in rect: CGRect) {
        guard !HiddenLayout.active, let host else { return }
        // A SwiftUI template takes the foreground style, which this view does not carry.
        guard image.renderingMode != .alwaysTemplate else { nashiUnimplemented("Image(uiImage:) template rendering") }
        let layer = UIImageView(image: image).layer
        let destination = drawingView ?? host
        layer.frame = destination.convert(rect, from: host.window)
        destination.layer.addSublayer(layer)
        colorLayers.append(layer)
    }

    /// The set's chevron at the trailing edge of a linked list row, pointing away from the leading edge
    /// (PROMPT.md §2.2 item 10). Its box, insets and color are those of the SwiftUI/List/link_mark_* recordings.
    fileprivate func drawDisclosureMark(in row: CGRect, enabled: Bool, environment: EnvironmentValues) {
        let size = CGSize(width: 7, height: 12)
        let scale = UIScreen.main.scale
        let rightToLeft = environment.layoutDirection == .rightToLeft
        let traits = UITraitCollection(userInterfaceStyle: environment.colorScheme == .dark ? .dark : .light)
        let color = UIColor.tertiaryLabel.resolvedColor(with: traits).cgColor
        let mark = SystemIcon.image(named: "chevron.right", weight: .regular, size: size,
                                    fitting: CGRect(origin: .zero, size: size),
                                    color: enabled ? color : color.copy(alpha: color.alpha / 2)!,
                                    scale: scale, mirrored: rightToLeft)!
        // The recorded insets differ by a pixel between the two directions.
        let x = rightToLeft ? row.minX + 8 / 3 : row.maxX - 7 / 3 - size.width
        let origin = CGPoint(x: (x * scale).rounded() / scale, y: ((row.midY - size.height / 2) * scale).rounded() / scale)
        drawImage(mark, in: CGRect(origin: origin, size: size))
    }

    fileprivate func drawIndicator(in rect: CGRect, color: UIColor) {
        guard !HiddenLayout.active, let host else { return }
        let destination = drawingView ?? host
        let container = IndicatorContainer(frame: destination.convert(rect, from: host.window))
        container.layer.anchorPoint = .zero
        container.frame = destination.convert(rect, from: host.window)
        let content = IndicatorContainer(frame: container.bounds)
        let image = UIImageView(frame: content.bounds)
        var spokes: [CALayer] = []
        for index in 0..<12 {
            let angle = CGFloat(index) * .pi / 6
            let spoke = CALayer()
            spoke.backgroundColor = color.cgColor
            spoke.opacity = Float(index + 1) / 12
            spoke.cornerRadius = 1
            spoke.frame = CGRect(x: 9 + 7 * cos(angle), y: 9 + 7 * sin(angle), width: 2, height: 2)
            image.layer.addSublayer(spoke)
            spokes.append(spoke)
        }
        content.addSubview(image)
        container.addSubview(content)
        container.isUserInteractionEnabled = false
        destination.addSubview(container)
        container.animate(spokes)
        indicatorViews.append(container)
    }

    // Field offsets come from the official Swift ReflectionMirror.swift SPI.
    // Work on an independent value copy; the typed assignment also replaces immutable stored fields.
    private func transformProperties<V>(_ input: V, _ transform: (any DynamicProperty, Int) -> any DynamicProperty) -> V {
        var result = input
        var slot = 0
        _forEachField(of: V.self, options: _EachFieldOptions(rawValue: 1 << 1)) { _, offset, type, _ in
            defer { slot += 1 }
            if let type = type as? any DynamicProperty.Type {
                @MainActor func field<P: DynamicProperty>(_ type: P.Type) {
                    withUnsafeMutablePointer(to: &result) { pointer in
                        let field = UnsafeMutableRawPointer(pointer).advanced(by: offset).assumingMemoryBound(to: P.self)
                        let value = transform(field.pointee, slot)
                        field.pointee = value as! P
                    }
                }
                field(type)
            }
            return true
        }
        return result
    }

    func prepare<V>(_ input: V, node: ViewNode, environment: EnvironmentValues, inputChanged: Bool, path: [Int] = []) -> V {
        transformProperties(input) { value, slot in
            let fieldPath = path + [slot]
            if var property = value as? any MountProperty {
                property.mount(on: node, slot: fieldPath, environment: environment, inputChanged: inputChanged)
                return property as! any DynamicProperty
            }
            if var property = value as? any ExternalMountProperty {
                var storage = node.externalProperties[fieldPath]
                property.mount(environment: environment, storage: &storage, initialRender: !hasRendered, invalidate: { [weak node] in
                    node?.deliverExternalChange()
                }, refresh: { node.needsInstallationRefresh = true; node.dirty = true })
                node.externalProperties[fieldPath] = storage
                return property as! any DynamicProperty
            }
            return prepare(value, node: node, environment: environment, inputChanged: inputChanged, path: fieldPath)
        }
    }

    func updated<V>(_ input: V, initial: Bool = false) -> V {
        transformProperties(input) { value, _ in
            var property: any DynamicProperty = value is any MountProperty || value is any ExternalMountProperty ? value : updated(value, initial: initial)
            // An environment-containing property gets an installation update on a copy.
            if initial && containsEnvironmentFields(property) {
                var installation = property
                installation.update()
            }
            property.update()
            return property
        }
    }

    private func buildBody<V: View>(_ input: V, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let changed = node.previous.map { node.changedInput($0, input, revision: revision) } ?? true
        // Equal view inputs keep the last evaluated value. A local state or environment
        // invalidation reevaluates that value rather than an input suppressed by equality.
        let evaluatedInput = !changed && input is any Equatable ? (node.previous as? V ?? input) : input
        let mounted = prepare(evaluatedInput, node: node, environment: environment, inputChanged: node.inputRevision >= 0 && node.inputRevision != revision)
        if node.dirty || node.previous == nil || changed {
            node.bodyRevision = nextRevision()
            node.dirty = false
            let initial = node.previous == nil
            node.previous = evaluatedInput
            node.body = EvaluationContext.evaluate(on: node) {
                let prepared = updated(mounted, initial: initial)
                if node.externalProperties.isEmpty { return prepared.body }
                return withObservationTracking { prepared.body } onChange: { [weak node] in
                    node?.invalidateObservedProperty()
                }
            }
            node.finishEvaluation()
        }
        node.inputRevision = revision
        var layout = build(node.body!, node: node.child(0), environment: environment, revision: node.bodyRevision)
        if isBuildingList && layout.members == nil && layout.listEntries == nil { layout.rowIdentity = ObjectIdentifier(node) }
        return layout
    }
}

private final class UnresolvedRedLayer: CALayer {
    override var backgroundColor: CGColor? {
        get { nashiUnimplemented("Color.red resolution") }
        set { nashiUnimplemented("Color.red resolution") }
    }
}

private final class UnresolvedBlurLayer: CALayer {
    override var backgroundColor: CGColor? {
        get { nashiUnimplemented("View.blur(radius:opaque:)") }
        set { nashiUnimplemented("View.blur(radius:opaque:)") }
    }
}

@MainActor internal final class HostingView: UIView {
    let engine: ViewEngine
    var root: any View {
        didSet {
            engine.rootRevision = engine.nextRevision()
            engine.changePending = true
            engine.invalidate()
        }
    }
    init(root: any View, engine: ViewEngine) {
        self.engine = engine
        self.root = root
        super.init(frame: UIScreen.main.bounds)
        backgroundColor = .systemBackground
        engine.host = self
        nashiKeepDirection(self)
        nashiObserveStyle(self) { [weak engine] in
            engine?.changePending = true
            engine?.invalidate()
        }
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardDidChange),
                                               name: NSNotification.Name("NashiKeyboardDidChange"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(accessibilityClientDidArrive),
                                               name: NSNotification.Name("NashiAccessibilityClientDidArrive"), object: nil)
    }
    @objc private func keyboardDidChange() { engine.invalidate() }
    @objc private func accessibilityClientDidArrive() { engine.accessibilityClientDidArrive() }
    required init?(coder: NSCoder) { nashiUnimplemented("HostingView.init(coder:)") }
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        // Hosted navigation handles SwiftUI gestures in this view, while its
        // UIKit search field needs direct input and responder focus.
        guard hit === self else { return hit }
        for region in engine.searchInputRegions.reversed() {
            if let input = region.hitTest(region.convert(point, from: self), with: event),
               input is NavigationSearchFieldContent || input is NavigationSearchCloseButton {
                return input
            }
        }
        return hit
    }
    private var pressed: ViewEngine.TapRegion?
    private var dragging: FormDragRegion?
    private var lastTap: (ObjectIdentifier, TimeInterval, Int)?
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let point = touch.location(in: window)
        engine.touchList(at: point)
        dragging = engine.dragRegions.first { $0.thumb.contains(point) }
        if let dragging { dragging.editing(true); return }
        pressed = engine.tapRegions.first { $0.contains(point) }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let dragging, let touch = touches.first { dragging.move(touch.location(in: window)) }
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        pressed = nil
        let previous = dragging
        dragging = nil
        previous?.editing(false)
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let active = dragging {
            dragging = nil
            if let touch = touches.first { active.move(touch.location(in: window)) }
            active.editing(false)
            return
        }
        let previous = pressed
        pressed = nil
        guard let touch = touches.first, let previous,
              let region = engine.tapRegions.first(where: { $0.node == previous.node && $0.contains(touch.location(in: window)) }) else { return }
        let count: Int
        if let lastTap, lastTap.0 == region.node, touch.timestamp - lastTap.1 <= 0.3 {
            count = lastTap.2 + 1
        } else { count = 1 }
        if count == region.count {
            lastTap = nil
            region.action.perform()
        } else { lastTap = (region.node, touch.timestamp, count) }
    }
    private var opaque = true
    override var isOpaque: Bool { get { opaque } set { opaque = newValue } }
    override func didMoveToWindow() { super.didMoveToWindow(); setNeedsLayout() }
    override func layoutSubviews() {
        guard let window else { return }
        let safe = safeAreaInsets
        let bottom = max(safe.bottom, engine.keyboardOverlap(convert(bounds, to: window)))
        let rect = CGRect(x: safe.left, y: safe.top,
                          width: max(0, bounds.width - safe.left - safe.right),
                          height: max(0, bounds.height - safe.top - bottom))
        engine.render(root, in: convert(rect, to: window))
    }
}

internal struct AxisConstraint {
    var minimum: CGFloat? = nil
    var ideal: CGFloat? = nil
    var maximum: CGFloat? = nil
    var fixed: CGFloat? = nil

    func proposal(_ offered: CGFloat) -> CGFloat {
        if let fixed { return fixed }
        let value = offered.isNaN || offered == .greatestFiniteMagnitude ? ideal ?? offered : offered
        if value.isNaN { return value }
        return min(max(value, minimum ?? 0), maximum ?? .infinity)
    }

    func answer(_ offered: CGFloat, child: CGFloat) -> CGFloat {
        if let fixed { return fixed }
        if offered.isNaN || offered == .greatestFiniteMagnitude { return min(max(child, minimum ?? 0), maximum ?? .infinity) }
        let bounded = proposal(offered)
        switch (minimum, maximum) {
        case (.some, .some): return bounded
        case (.some, nil): return max(child, minimum!)
        case (nil, .some): return min(max(child, bounded), maximum!)
        case (nil, nil): return child
        }
    }
}

internal enum LayoutOperation {
    case frame(AxisConstraint, AxisConstraint, Alignment)
    case padding(EdgeInsets)
    case aspect(CGFloat?, ContentMode)
    case hidden
    case safe(SafeAreaRegions, Edge.Set)
}

private func idealDimension(_ value: CGFloat) -> CGFloat {
    value.isNaN || value == .greatestFiniteMagnitude ? 10 : max(0, value)
}

@MainActor private func placed(_ size: CGSize, in rect: CGRect, alignment: Alignment, environment: EnvironmentValues) -> CGRect {
    let x = environment.layoutDirection == .rightToLeft ? 1 - alignment.horizontal.fraction : alignment.horizontal.fraction
    return CGRect(x: rect.minX + (rect.width - size.width) * x, y: rect.minY + (rect.height - size.height) * alignment.vertical.fraction, width: size.width, height: size.height)
}

internal nonisolated struct LayoutModifierView<Content: View>: View, LayoutView, InitialInputRefresh {
    let content: Content
    let operation: LayoutOperation
    fileprivate var requiresInitialRefresh: Bool {
        if case .frame = operation { return true }
        return false
    }
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        func applyToMembers(_ transform: @MainActor (ViewLayout) -> ViewLayout) -> ViewLayout {
            guard let members = child.members, members.count > 1 else { return transform(child) }
            let modified = members.map(transform)
            let axis = EvaluationContext.overlaysContent.value ? nil : stackAxis.value ?? false
            var layout = stackLayout(modified, axis: axis, spacing: nil, alignment: .center, environment: environment)
            layout.members = modified
            return layout
        }
        switch operation {
        case let .frame(x, y, alignment):
            return applyToMembers { child in
                @MainActor func childSize(_ offer: CGSize) -> CGSize {
                    child.size(CGSize(width: x.proposal(offer.width), height: y.proposal(offer.height)))
                }
                return ViewLayout(count: child.count, sizing: { offer in
                    let size = childSize(offer)
                    return CGSize(width: x.answer(offer.width, child: size.width), height: y.answer(offer.height, child: size.height))
                }, zeroSpacingEdges: engine.isBuildingList && child.spacer ? child.zeroSpacingEdges : [], draw: { rect, proposal in
                    child.render(in: placed(childSize(rect.size), in: rect, alignment: alignment, environment: environment),
                                 proposal: CGSize(width: x.proposal(proposal.width), height: y.proposal(proposal.height)))
                })
            }
        case let .padding(insets):
            let left = environment.layoutDirection == .rightToLeft ? insets.trailing : insets.leading
            let horizontal = insets.leading + insets.trailing
            let vertical = insets.top + insets.bottom
            return applyToMembers { child in
                ViewLayout(count: child.count, sizing: { offer in
                    let size = child.size(CGSize(width: max(0, offer.width - horizontal), height: max(0, offer.height - vertical)))
                    return CGSize(width: max(0, size.width + horizontal), height: max(0, size.height + vertical))
                }, textSpacing: insets.top == 0 && insets.bottom == 0 ? child.textSpacing : nil, draw: { rect, proposal in
                    child.render(in: CGRect(x: rect.minX + left, y: rect.minY + insets.top,
                                            width: max(0, rect.width - horizontal), height: max(0, rect.height - vertical)),
                                 proposal: CGSize(width: max(0, proposal.width - horizontal), height: max(0, proposal.height - vertical)))
                })
            }
        case let .aspect(ratio, mode):
            let ideal = child.size(CGSize(width: CGFloat.nan, height: CGFloat.nan))
            let aspect = ratio ?? (ideal.height > 0 ? ideal.width / ideal.height : 1)
            func proposed(_ offer: CGSize) -> CGSize {
                guard aspect.isFinite && aspect > 0 else { return offer }
                let absentWidth = offer.width.isNaN || offer.width == .greatestFiniteMagnitude
                let absentHeight = offer.height.isNaN || offer.height == .greatestFiniteMagnitude
                if absentWidth && absentHeight { return ideal }
                if absentWidth && !absentHeight { return CGSize(width: offer.height * aspect, height: offer.height) }
                if absentHeight && !absentWidth { return CGSize(width: offer.width, height: offer.width / aspect) }
                let w = absentWidth ? ideal.width : offer.width
                let h = absentHeight ? ideal.height : offer.height
                let height = mode == .fit ? min(w / aspect, h) : max(w / aspect, h)
                return CGSize(width: height * aspect, height: height)
            }
            return ViewLayout(count: child.count, sizing: { child.size(proposed($0)) },
                              draw: { child.render(in: $0, proposal: proposed($1)) })
        case .hidden:
            return ViewLayout(barButton: child.barButton, isHidden: true, count: child.count, options: child.options, sizing: child.size, spacer: child.spacer, zeroSpacingEdges: child.zeroSpacingEdges, textSpacing: child.textSpacing, draw: { rect, proposal in
                HiddenLayout.$active.withValue(true) { child.render(in: rect, proposal: proposal) }
            })
        case let .safe(regions, edges):
            return ViewLayout(count: child.count, options: child.options, sizing: child.size, spacer: child.spacer, zeroSpacingEdges: child.zeroSpacingEdges, textSpacing: child.textSpacing, draw: { rect, proposal in
                guard let host = engine.host, host.window != nil || engine.detachedSheetInsets != nil else { return child.render(in: rect, proposal: proposal) }
                let area = engine.safeArea(of: host)
                let container = regions.contains(.container)
                guard container || regions.contains(.keyboard) && area.keyboard > area.container.bottom else { return child.render(in: rect, proposal: proposal) }
                let bounds = area.frame
                let safe = area.container
                var expanded = rect
                if container, edges.contains(.top), rect.minY <= bounds.minY + safe.top {
                    expanded.origin.y = bounds.minY
                    expanded.size.height += rect.minY - bounds.minY
                }
                // Under a keyboard the bottom moves only for a modifier that names its region.
                let covered = area.keyboard > safe.bottom
                if edges.contains(.bottom), !covered || regions.contains(.keyboard),
                   rect.maxY >= bounds.maxY - area.insets(endingAt: rect.maxY).bottom {
                    let kept = container ? 0 : safe.bottom
                    let maxY = kept > 0 ? max(rect.maxY, bounds.maxY - kept) : bounds.maxY
                    expanded.size.height = maxY - expanded.minY
                }
                if container, edges.contains(.leading), rect.minX <= bounds.minX + safe.left {
                    expanded.origin.x = bounds.minX
                    expanded.size.width += rect.minX - bounds.minX
                }
                if container, edges.contains(.trailing), rect.maxX >= bounds.maxX - safe.right {
                    expanded.size.width = bounds.maxX - expanded.minX
                }
                // A view takes the larger area in the dimensions it grows in, and stays where it is in the others.
                let size = child.size(expanded.size)
                let resting = child.size(rect.size)
                let x = size.width == resting.width ? rect.midX : expanded.midX
                let y = size.height == resting.height ? rect.midY : expanded.midY
                return child.render(in: CGRect(x: x - size.width / 2, y: y - size.height / 2, width: size.width, height: size.height))
            })
        }
    }
}

internal nonisolated struct LayeredLayoutView<Content: View, Background: View>: View, LayoutView {
    let content: Content
    let background: Background
    let alignment: Alignment
    var inFront = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        func layered(_ base: ViewLayout, memberIndex: Int) -> ViewLayout {
            let layer = EvaluationContext.overlaysContent.withValue(true) {
                stackAxis.$value.withValue(nil) {
                    engine.build(background, node: node.child(memberIndex + 1), environment: environment, revision: revision)
                }
            }
            return ViewLayout(count: base.count, options: base.options, isScrollingList: base.isScrollingList, sizing: base.size, spacer: base.spacer, zeroSpacingEdges: base.zeroSpacingEdges, textSpacing: base.textSpacing, draw: { rect, proposal in
                let layerRect = placed(layer.size(rect.size), in: rect, alignment: alignment, environment: environment)
                if inFront {
                    var preferences = base.render(in: rect, proposal: proposal)
                    merge(&preferences, layer.render(in: layerRect, proposal: rect.size))
                    return preferences
                }
                var preferences = layer.render(in: layerRect, proposal: rect.size)
                let contentPreferences = base.render(in: rect, proposal: proposal)
                if base.isScrollingList {
                    // A list contributes its default for keys produced only by its background.
                    for key in Array(preferences.keys) where contentPreferences[key] == nil {
                        guard var preference = preferences[key] else { continue }
                        preference.value = preference.reduce(preference.value, preference.defaultValue())
                        preference.individualValues = nil
                        preferences[key] = preference
                    }
                }
                merge(&preferences, contentPreferences)
                return preferences
            })
        }
        if let members = child.members, inFront || members.count > 1 {
            let decorated = members.enumerated().map { layered($0.element, memberIndex: $0.offset) }
            let axis = inFront ? stackAxis.value : (EvaluationContext.overlaysContent.value ? nil : stackAxis.value ?? false)
            var result = stackLayout(decorated, axis: axis, spacing: nil, alignment: .center, environment: environment)
            result.members = decorated
            result.options = decorated.flatMap(\.options)
            result.barButton = child.barButton
            return result
        }
        var result = layered(child, memberIndex: 0)
        result.barButton = child.barButton
        result.isImage = child.isImage
        return result
    }
}

internal nonisolated struct StyleLayoutView<Content: View, Style: ShapeStyle>: View, LayoutView {
    let content: Content
    let style: Style
    let edges: Edge.Set
    var inFront = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        guard let color = style as? Color else {
            if inFront { nashiUnimplemented("View.overlay(_:ignoresSafeAreaEdges:)") }
            nashiUnimplemented("View.background(_:ignoresSafeAreaEdges:)")
        }
        return LayeredLayoutView(content: content, background: color.ignoresSafeArea(edges: edges), alignment: .center, inFront: inFront)
            .layout(engine: engine, node: node, environment: environment, revision: revision)
    }
}

extension Spacer: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let axis = stackAxis.value
        let minimum = minLength ?? 8
        return ViewLayout(count: 1, sizing: { offer in
            func length(_ dimension: CGFloat) -> CGFloat {
                !dimension.isNaN && dimension != .greatestFiniteMagnitude ? max(minimum, dimension) : minimum
            }
            return CGSize(width: axis == false ? 0 : length(offer.width), height: axis == true ? 0 : length(offer.height))
        }, spacer: true, zeroSpacingEdges: .all)
    }
}

private enum HiddenLayout {
    @TaskLocal static var active = false
}

private enum stackAxis {
    @TaskLocal static var value: Bool? = nil
}

private enum dividerAxis {
    @TaskLocal static var value: Bool? = nil
}

@MainActor private func stackLayout(_ children: [ViewLayout], axis: Bool?, spacing: CGFloat?, alignment: Alignment, environment: EnvironmentValues) -> ViewLayout {
    let children = children.filter { $0.count > 0 }
    let firstEdge: Edge.Set = axis == true ? .leading : .top
    let lastEdge: Edge.Set = axis == true ? .trailing : .bottom
    var zeroSpacingEdges: Edge.Set = []
    if axis != nil {
        if children.first?.zeroSpacingEdges.contains(firstEdge) == true {
            zeroSpacingEdges.insert(firstEdge)
        }
        if children.last?.zeroSpacingEdges.contains(lastEdge) == true {
            zeroSpacingEdges.insert(lastEdge)
        }
    }
    func gap(after index: Int) -> CGFloat {
        if let spacing { return spacing }
        let before = children[index].zeroSpacingEdges.contains(lastEdge)
        let after = children[index + 1].zeroSpacingEdges.contains(firstEdge)
        if before || after { return 0 }
        if axis == false {
            let previous = children[index].textSpacing, next = children[index + 1].textSpacing
            if previous?.leading != nil, let leading = next?.leading {
                let scale = UIScreen.main.scale
                return max(0, (leading * scale).rounded(.up) / scale)
            }
            if let distance = [previous?.below, next?.above].compactMap({ $0 }).max() { return max(0, distance) }
        }
        return 8
    }
    func sizes(_ offer: CGSize) -> ([CGSize], [CGSize], CGSize) {
        guard let axis else {
            let primary = children.filter { !$0.spacer }
            let measured = (primary.isEmpty ? children : primary).map { $0.size(offer) }
            let size = CGSize(width: measured.map(\.width).max() ?? 0, height: measured.map(\.height).max() ?? 0)
            return (children.map { $0.size(size) }, children.map { _ in size }, size)
        }
        func main(_ size: CGSize) -> CGFloat { axis ? size.width : size.height }
        func cross(_ size: CGSize) -> CGFloat { axis ? size.height : size.width }
        func make(_ main: CGFloat, _ cross: CGFloat) -> CGSize { axis ? CGSize(width: main, height: cross) : CGSize(width: cross, height: main) }
        let gaps = children.indices.dropLast().map { gap(after: $0) }
        let gapTotal = gaps.reduce(0, +)
        let available = main(offer)
        let other = cross(offer)
        var remaining = available - gapTotal
        var result = Array(repeating: CGSize.zero, count: children.count)
        var offers = result
        let order = children.indices.sorted {
            if children[$0].spacer != children[$1].spacer { return !children[$0].spacer }
            if children[$0].spacer {
                return main(children[$0].size(make(0, other))) > main(children[$1].size(make(0, other)))
            }
            @MainActor func flexibility(_ index: Int) -> CGFloat {
                let low = main(children[index].size(make(0, other)))
                let high = main(children[index].size(make(.infinity, other)))
                return high - low
            }
            return flexibility($0) < flexibility($1)
        }
        for (rank, index) in order.enumerated() {
            let pending = order[rank...]
            let peers = pending.filter { children[$0].spacer == children[index].spacer }
            let reserved = pending.filter { children[$0].spacer && !children[index].spacer }
                .map { main(children[$0].size(make(0, other))) }.reduce(0, +)
            let share: CGFloat
            if available == .infinity {
                share = .infinity
            } else if available.isFinite && available != .greatestFiniteMagnitude {
                share = max(0, (remaining - reserved) / CGFloat(peers.count))
            } else {
                share = .nan
            }
            offers[index] = make(share, other)
            result[index] = children[index].size(offers[index])
            remaining -= main(result[index])
        }
        return (result, offers, make(result.map(main).reduce(gapTotal, +), result.map(cross).max() ?? 0))
    }
    // A layered stack of one view asks what that view asks (FormControls memo, "Rows that contain text").
    let textSpacing = axis == true ? TextSpacing(row: children.compactMap(\.textSpacing),
                                                  onlyTexts: children.allSatisfy { $0.spacer || $0.textSpacing?.leading != nil })
        : axis == nil && children.count == 1 ? children[0].textSpacing : nil
    return ViewLayout(count: 1, sizing: { sizes($0).2 }, zeroSpacingEdges: zeroSpacingEdges, textSpacing: textSpacing, draw: { rect, proposal in
        var offer = rect.size
        if axis == true, proposal.height < offer.height { offer.height = proposal.height }
        if axis == false, proposal.width < offer.width { offer.width = proposal.width }
        let (answers, offers, _) = sizes(offer)
        var preferences: Preferences = [:]
        let rtl = environment.layoutDirection == .rightToLeft
        var offset: CGFloat = 0
        for index in children.indices {
            let size = answers[index]
            var childRect = placed(size, in: rect, alignment: alignment, environment: environment)
            if let axis {
                if axis { childRect.origin.x = rtl ? rect.maxX - offset - size.width : rect.minX + offset }
                else { childRect.origin.y = rect.minY + offset }
                offset += axis ? size.width : size.height
                if index + 1 < children.count { offset += gap(after: index) }
            }
            merge(&preferences, children[index].render(in: childRect, proposal: offers[index]))
        }
        return preferences
    })
}

extension VStack: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = dividerAxis.$value.withValue(false) {
            stackAxis.$value.withValue(false) {
                EvaluationContext.overlaysContent.withValue(false) {
                    engine.build(content, node: node.child(0), environment: environment, revision: revision)
                }
            }
        }
        return stackLayout(child.members ?? [child], axis: false, spacing: spacing, alignment: Alignment(horizontal: alignment, vertical: .center), environment: environment)
    }
}
extension HStack: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = dividerAxis.$value.withValue(true) {
            stackAxis.$value.withValue(true) {
                EvaluationContext.overlaysContent.withValue(false) {
                    engine.build(content, node: node.child(0), environment: environment, revision: revision)
                }
            }
        }
        return stackLayout(child.members ?? [child], axis: true, spacing: spacing, alignment: Alignment(horizontal: .center, vertical: alignment), environment: environment)
    }
}
extension ZStack: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = dividerAxis.$value.withValue(nil) {
            stackAxis.$value.withValue(nil) { engine.build(content, node: node.child(0), environment: environment, revision: revision) }
        }
        return stackLayout(child.members ?? [child], axis: nil, spacing: nil, alignment: alignment, environment: environment)
    }
}

// Update actions run after the preferences of the newly rendered tree.
internal nonisolated struct AppearanceView<Content: View>: View, LayoutView {
    let content: Content
    let appear: (() -> Void)?
    let disappear: (() -> Void)?
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let position = engine.updatePosition
        let result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        if engine.isRendering {
            node.isAppearanceNode = true
            let visible = result.count > 0 && (engine.navigationScreen?.isVisible ?? true)
            if visible && node.updateValue == nil {
                node.updateValue = true
                if let appear {
                    let nested = result.count > 1 ? engine.takeUpdates(from: position) : []
                    engine.enqueueUpdate(appear)
                    engine.appendUpdates(nested)
                    // A searchable navigation list presents its shell before
                    // realizing rows beneath an enclosing appearance action.
                    if result.isScrollingList, let screen = engine.navigationScreen,
                       screen.hasUnrealizedList, screen.search != nil || environment[SearchConfigurationKey.self] != nil {
                        screen.defersSearchRowPresentation = true
                    }
                }
            } else if !visible && node.updateValue != nil {
                node.updateValue = nil
                if let removal = node.removal { engine.enqueueRemoval(removal) }
            }
            node.removal = visible ? disappear : nil
        }
        return result
    }
}

internal nonisolated struct ChangeView<Content: View, Value: Equatable>: View, LayoutView {
    let content: Content
    let value: Value
    let initial: Bool
    let usesPreviousAction: Bool
    let action: (Value, Value) -> Void
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        if engine.isRendering {
            let previous = node.updateValue as? Self
            node.updateValue = self
            if let previous {
                if previous.value != value {
                    let callback = usesPreviousAction ? previous.action : action
                    engine.enqueueUpdate { callback(previous.value, value) }
                }
            } else if initial {
                engine.enqueueUpdate { action(value, value) }
            }
        }
        return result
    }
}

private final class ReceiveStorage<P: Publisher> where P.Failure == Never {
    var publisher: P
    var action: (P.Output) -> Void
    var subscription: AnyCancellable?
    init(publisher: P, action: @escaping (P.Output) -> Void) {
        self.publisher = publisher
        self.action = action
    }
}

internal nonisolated struct ReceiveView<Content: View, P: Publisher>: View, LayoutView where P.Failure == Never {
    let content: Content
    let publisher: P
    let action: (P.Output) -> Void
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        guard engine.isRendering else { return result }
        let storage: ReceiveStorage<P>
        if let previous = node.updateValue as? ReceiveStorage<P> {
            storage = previous
            storage.action = action
            if node.inputRevision != revision && !equal(storage.publisher, publisher, structural: true) {
                storage.subscription?.cancel()
                storage.subscription = nil
                storage.publisher = publisher
            }
        } else {
            storage = ReceiveStorage(publisher: publisher, action: action)
            node.updateValue = storage
            node.removal = { storage.subscription?.cancel() }
        }
        node.inputRevision = revision
        if storage.subscription == nil {
            storage.subscription = publisher.sink { [weak storage, weak engine] value in
                guard let storage else { return }
                if Thread.isMainThread {
                    MainActor.assumeIsolated {
                        if let engine, engine.isRendering {
                            engine.enqueueDelivery { storage.action(value) }
                        } else { storage.action(value) }
                    }
                } else { storage.action(value) }
            }
        }
        return result
    }
}

extension EquatableView: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if let previous = node.updateValue as? Content {
            if node.inputRevision != revision {
                let first = !node.hasComparedInputs
                node.hasComparedInputs = true
                if first || _isPOD(Content.self) || previous != content {
                    node.updateValue = content
                    node.bodyRevision = engine.nextRevision()
                }
            }
        } else {
            node.updateValue = content
            node.bodyRevision = engine.nextRevision()
        }
        node.inputRevision = revision
        return engine.build(node.updateValue as! Content, node: node.child(0), environment: environment, revision: node.bodyRevision)
    }
}


@MainActor private final class IndicatorContainer: UIView {
    private var timer: Timer?
    private var spokes: [CALayer] = []
    private var phase = 0
    func animate(_ spokes: [CALayer]) {
        self.spokes = spokes
        timer = Timer.scheduledTimer(withTimeInterval: 1 / 12, repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }
            MainActor.assumeIsolated {
                self.phase = (self.phase + 1) % self.spokes.count
                for (index, spoke) in self.spokes.enumerated() {
                    spoke.opacity = Float((index + self.phase) % self.spokes.count + 1) / Float(self.spokes.count)
                }
            }
        }
    }
    func stop() {
        timer?.invalidate()
        timer = nil
    }
}

internal nonisolated struct CircularIndicator: View, LayoutView {
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        requireNoTint(environment)
        return ViewLayout(count: 1, sizing: { _ in CGSize(width: 20, height: 20) }, draw: { rect, _ in
            // The light color stays as it was; the dark one is the dynamic secondary label (ADR-0301).
            engine.drawIndicator(in: rect, color: environment.colorScheme == .dark ? environment.resolved(.secondaryLabel) : .gray)
            return [:]
        })
    }
}

internal nonisolated struct ProgressStyleLayoutView<Content: View, Style: ProgressViewStyle>: View, LayoutView {
    let content: Content
    let style: Style
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        guard style is CircularProgressViewStyle else { nashiUnimplemented("View.progressViewStyle(_:)") }
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

extension Image: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let intrinsic = image.size
        let rendered = caps.map { image.resizableImage(withCapInsets: UIEdgeInsets(top: $0.top, left: $0.leading, bottom: $0.bottom, right: $0.trailing), resizingMode: mode == .stretch ? .stretch : .tile) } ?? image
        return ViewLayout(isImage: true, count: 1, sizing: { offer in
            guard caps != nil else { return intrinsic }
            func dimension(_ value: CGFloat, ideal: CGFloat) -> CGFloat {
                value.isNaN || value == .greatestFiniteMagnitude ? ideal : max(0, value)
            }
            return CGSize(width: dimension(offer.width, ideal: intrinsic.width), height: dimension(offer.height, ideal: intrinsic.height))
        }, draw: { rect, _ in
            engine.drawImage(rendered, in: rect)
            return [:]
        })
    }
}

internal nonisolated enum TapAction {
    case button(@MainActor () -> Void)
    case gesture(() -> Void)
    @MainActor func perform() {
        switch self {
        case .button(let action): action()
        case .gesture(let action): action()
        }
    }
}

internal nonisolated struct TapLayoutView<Content: View>: View, LayoutView {
    let content: Content
    let count: Int
    let action: TapAction
    let isButton: Bool
    var tintsShapes = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var labelEnvironment = environment
        if isButton { labelEnvironment.multilineTextAlignment = .center }
        if tintsShapes { labelEnvironment.isButtonLabel = true }
        var child = engine.build(content, node: node.child(0), environment: labelEnvironment, revision: revision)
        if isButton, let members = child.members {
            child = stackLayout(members, axis: true, spacing: nil, alignment: .center, environment: labelEnvironment)
        }
        func wrap(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.draw = { rect, proposal in
                let preferences = layout.draw(rect, proposal)
                if environment.isEnabled && count > 0 && !rect.isEmpty && !HiddenLayout.active {
                    let masks = layout.hitShape.map {
                        [ViewEngine.HitMask(rect: rect, path: $0(rect), evenOdd: layout.hitEvenOdd)]
                    } ?? []
                    engine.tapRegions.append(.init(node: ObjectIdentifier(node), rect: rect, count: count, action: action, masks: masks))
                }
                return preferences
            }
            return result
        }
        if isButton {
            // Only `Button` tints the shapes of its label; a navigation link does not.
            let button = tintsShapes ? BarButton(isText: Content.self == Text.self, isImage: child.isImage) : nil
            if child.count == 0 {
                return ViewLayout(barButton: button, count: 1, sizing: { _ in .zero }, zeroSpacingEdges: .all)
            }
            child.barButton = button
            child.count = 1
        } else if let members = child.members {
            child.members = members.map(wrap)
        }
        return wrap(child)
    }
}

internal nonisolated struct BlurLayoutView<Content: View>: View, LayoutView {
    let content: Content
    let radius: CGFloat
    let opaque: Bool
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        guard radius != 0 else { return child }
        func mark(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.draw = { rect, proposal in
                engine.withBlur(radius, opaque: opaque, in: rect) { layout.draw(rect, proposal) }
            }
            result.members = layout.members?.map(mark)
            return result
        }
        return mark(child)
    }
}

internal nonisolated struct AppearanceEffectView<Content: View>: View, LayoutView {
    enum Effect {
        case animation(Animation?), disabled(Bool), flips(Bool), offset(CGSize), opacity(Double)
    }
    let content: Content
    let effect: Effect
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var next = environment
        if case let .disabled(disabled) = effect { next.isEnabled = next.isEnabled && !disabled }
        let child = engine.build(content, node: node.child(0), environment: next, revision: revision)
        func wrap(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.members = layout.members?.map(wrap)
            result.draw = { rect, proposal in
                switch effect {
                case let .offset(distance):
                    let x = environment.layoutDirection == .rightToLeft ? -distance.width : distance.width
                    return layout.draw(rect.offsetBy(dx: x, dy: distance.height), proposal)
                case let .opacity(value):
                    return engine.withOpacity(value) { layout.draw(rect, proposal) }
                default:
                    return layout.draw(rect, proposal)
                }
            }
            return result
        }
        return wrap(child)
    }
}

@MainActor private indirect enum ListEntry {
    case row(ViewLayout)
    case section(header: ViewLayout, rows: [ListEntry])
}

private enum ListAppearance {
    case insetGrouped, grouped, plain
}

private enum ListAppearanceKey: EnvironmentKey {
    static let defaultValue = ListAppearance.insetGrouped
}

/// Set for the header of a section in a list, whose text has its own default font and color.
internal enum ListHeaderKey: EnvironmentKey {
    static let defaultValue = false
}

internal nonisolated struct ListStyleView<Content: View, Style: ListStyle>: View, LayoutView {
    let content: Content
    let style: Style
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var environment = environment
        let appearance: ListAppearance
        switch style {
        case is InsetGroupedListStyle: appearance = .insetGrouped
        case is GroupedListStyle: appearance = .grouped
        case is PlainListStyle: appearance = .plain
        default: nashiUnimplemented("View.listStyle(_:)")
        }
        environment[ListAppearanceKey.self] = appearance
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

@MainActor private protocol ListHeaderTuple {
    var firstHeader: (any View)? { get }
}
extension TupleView: ListHeaderTuple {
    @MainActor fileprivate var firstHeader: (any View)? {
        children().first?.view
    }
}

extension Section: LayoutView where Parent: View, Content: View, Footer: View {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let headerNode = node.child(0)
        let header: ViewLayout
        var headerEnvironment = environment
        if engine.isBuildingList || engine.isDiscoveringListRows { headerEnvironment[ListHeaderKey.self] = true }
        if engine.isDiscoveringListRows {
            let value: any View = (self.header as? any ListHeaderTuple)?.firstHeader ?? self.header
            if value is EmptyView {
                header = ViewLayout()
            } else {
                let deferred = ListDeferredRow(node: headerNode) {
                    engine.build(value, node: headerNode, environment: headerEnvironment, revision: revision)
                }
                header = ViewLayout(count: 1, rowIdentity: ObjectIdentifier(headerNode), deferredRow: deferred)
            }
        } else {
            header = engine.build(self.header, node: headerNode, environment: headerEnvironment, revision: revision)
        }
        let contentNode = node.child(1)
        if engine.isBuildingList {
            if let previous = node.updateValue as? Parent, !equal(previous, self.header, structural: true) {
                contentNode.dirty = true
            }
            node.updateValue = self.header
        }
        let content = engine.build(content, node: contentNode, environment: environment, revision: revision)
        let members = (header.members ?? [header]) + (content.members ?? [content])
        var layout = stackLayout(members, axis: false, spacing: nil, alignment: .center, environment: environment)
        layout.members = members.filter { $0.count > 0 }
        layout.listEntries = [.section(header: header, rows: content.rows)]
        return layout
    }
}

@MainActor private final class ListDecoration: UIView {}

@MainActor private final class ListScrollContainer: UIScrollView {
    var refreshAction: (@Sendable () async -> Void)?
    lazy var refreshPresentation = RefreshIndicatorPresentation()
    var insets = UIEdgeInsets.zero
    weak var engine: ViewEngine?
    var hasLaidOut = false
    var installedUnderExpandedTitle = false
    var updating = false
    var indicatorFrame: CGRect?
    var usesScreenIndicatorClearance = false
    /// The part of the top inset that is a large title, which the indicator's track does not leave free.
    var collapsibleTitle: CGFloat = 0
    private var indicatorLayout: (top: CGFloat, bottom: CGFloat, height: CGFloat, overflows: Bool)?
    var preferenceOrder: [ObjectIdentifier] = []
    var mountedRowOrder: [ObjectIdentifier] = []
    var backingFrames: [ObjectIdentifier: CGRect] = [:]
    var dataRowOrder: [ObjectIdentifier] = []
    var dataRowFrames: [ObjectIdentifier: CGRect] = [:]
    var visibleRowIDs: Set<ObjectIdentifier> = []
    var scrollRevision = 0
    var hasHadRows = false
    var emptyUnderField: Int?
    var renderedScrollRevision = 0
    var presentsSearch = false
    /// The list's large title scrolls with its rows (NavigationStack memo, "The bar over scrolled content").
    var carriesTitle = false
    private(set) var titleCollapsed = false
    // The top inset an app's offset was set against.
    private var placedTop: CGFloat?

    /// An offset the app left above the top, which a layout under the same inset does not take back.
    var keptOverscroll: CGFloat? {
        carriesTitle && placedTop == insets.top && bounds.origin.y < -insets.top ? bounds.origin.y : nil
    }

    /// After a layout the title follows the offset the list was left at, which its own clamps may have moved.
    func settleTitle() {
        if carriesTitle { titleCollapsed = bounds.origin.y + insets.top >= 52 }
    }

    override var adjustedContentInset: UIEdgeInsets { insets }
    // S31: the recorded lists have no content inset, so their safe area is the adjusted inset.
    override var safeAreaInsets: UIEdgeInsets { insets }

    override var contentOffset: CGPoint {
        get { bounds.origin }
        set {
            precondition(newValue.x.isFinite && newValue.y.isFinite)
            let scale = UIScreen.main.scale
            var offset = CGPoint(x: (newValue.x * scale).rounded() / scale, y: (newValue.y * scale).rounded() / scale)
            guard offset != bounds.origin else { return }
            if !updating && carriesTitle {
                // The title's 52 points collapse or return, and the offset moves by as much.
                let collapses = offset.y + insets.top >= 52
                if collapses != titleCollapsed { offset.y += collapses ? 52 : -52 }
                titleCollapsed = collapses
                placedTop = insets.top
            }
            bounds.origin = offset
            if !updating {
                scrollRevision += 1
                updateIndicator(for: offset)
                engine?.invalidate()
            }
        }
    }

    var indicatorBottomExclusion: CGFloat {
        // The screen's lower scroll-indicator exclusion is 62 points, including
        // the safe-area inset of 34 points. UIKit/UIScrollView memo S23, S31.
        insets.bottom > 0 && usesScreenIndicatorClearance ? max(insets.bottom, 62) : insets.bottom
    }

    private var contentOverflows: Bool { contentSize.height + insets.top + insets.bottom > bounds.height }

    /// S31: a list's indicator takes a new frame when its track changes or its content stops overflowing,
    /// besides when the offset changes. A change of content that fits leaves it.
    func reviseIndicator() {
        let now = (top: insets.top - collapsibleTitle, bottom: indicatorBottomExclusion,
                   height: bounds.height, overflows: contentOverflows)
        let last = indicatorLayout
        indicatorLayout = now
        if let last, last.top != now.top || last.bottom != now.bottom || last.height != now.height
            || last.overflows && !now.overflows {
            updateIndicator(for: contentOffset)
        }
    }

    /// S31: a touch in the part of the list that nothing insets gives fitting content's indicator its length.
    func touched(at point: CGPoint) {
        guard !contentOverflows,
              bounds.inset(by: insets).contains(convert(point, from: window)) else { return }
        updateIndicator(for: contentOffset)
        engine?.invalidate()
    }

    fileprivate func updateIndicator(for offset: CGPoint) {
        let total = contentSize.height + insets.top + insets.bottom
        let track = max(0, bounds.height - insets.top - indicatorBottomExclusion - 6)
        let overflow = total - bounds.height
        let scale = UIScreen.main.scale
        guard overflow > 0 else {
            // S29: fitting content has its share of the track; before the first layout the list has none.
            guard indicatorLayout != nil else { indicatorFrame = nil; return }
            let length = max(7, total - (insets.top - collapsibleTitle) - indicatorBottomExclusion - 6)
            indicatorFrame = CGRect(x: bounds.width - 6,
                y: bounds.height - indicatorBottomExclusion - 3 - length, width: 3, height: length)
            return
        }
        let length = max(36, (track * bounds.height / total * scale).rounded() / scale)
        let progress = min(1, max(0, (offset.y + insets.top) / overflow))
        let position = ((insets.top + 3 + (track - length) * progress) * scale).rounded() / scale
        indicatorFrame = CGRect(x: bounds.width - 6, y: position, width: 3, height: length)
    }

    override func layoutSubviews() {
        // The list supplies its own row and indicator layout.
    }
}

// Material drawing is pending. Preserve the resting list edge-effect view geometry.
@MainActor private func addNavigationMaterial(to parent: UIView, height: CGFloat, atBottom: Bool, includesImage: Bool, top: CGFloat? = nil) {
    let region = ListDecoration(frame: CGRect(x: 0, y: top ?? (atBottom ? parent.bounds.height - height : 0),
                                               width: parent.bounds.width, height: height))
    region.alpha = 0
    region.isUserInteractionEnabled = false
    parent.addSubview(region)
    region.addSubview(UIView(frame: region.bounds))
    let overlay = UIView(frame: region.bounds)
    overlay.alpha = 0
    overlay.backgroundColor = .black
    region.addSubview(overlay)
    // The lower image starts 4.8 points into its region and is centred on the region's end.
    let imageHeight: CGFloat = atBottom ? 2 * (height - 4.8) : 332
    let imageCenter = atBottom ? height : 0
    let imageFrame = CGRect(x: -120, y: imageCenter - imageHeight / 2,
                            width: region.bounds.width + 240, height: imageHeight)
    let image = UIImageView(frame: includesImage ? imageFrame : .zero)
    image.alpha = includesImage ? 0.01 : 0
    image.isHidden = !includesImage
    region.addSubview(image)
}

@MainActor private final class ListDeferredRow {
    let node: ViewNode
    let build: () -> ViewLayout

    init(node: ViewNode, build: @escaping () -> ViewLayout) {
        self.node = node
        self.build = build
    }
}

// The corner of a section card as a rule of its row's size: three cubic curves, fitted to the recorded corners
// (List memo, "The section card's corners").
private enum SectionCardCorner {
    static let radius: CGFloat = 26
    // From the side edge to the top edge of a row tall enough for the whole curve: (in from the side, down from the top),
    // in radii.
    static let points: [(CGFloat, CGFloat)] = [
        (0, 1.540898), (0, 1.524044), (0, 0.873396), (0.048427, 0.748849), (0.105646, 0.408097),
        (0.408097, 0.105646), (0.748849, 0.048427), (0.873396, 0), (1.524044, 0), (1.540898, 0),
    ]
    // How far each of the first seven moves for each point by which half the row is shorter than the curve.
    static let shortening: [(CGFloat, CGFloat)] = [
        (-0.3563, 2.6327), (0.1539, 0.2671), (-0.1124, 0.5161), (-0.0481, 0.0693),
        (0.0219, -0.0487), (0.0318, -0.0069), (0.001, -0.0001),
    ]

    // The corner of a row of this size, from its top edge to its side.
    static func curve(_ size: CGSize) -> [CGPoint] {
        let short = max(0, points[0].1 * radius - size.height / 2)
        let controls = points.enumerated().map { index, point in
            let move = index < shortening.count ? shortening[index] : (0, 0)
            return CGPoint(x: point.0 * radius + move.0 * short, y: point.1 * radius + move.1 * short)
        }
        var result: [CGPoint] = []
        for first in [0, 3, 6] {
            for step in 0...32 {
                let t = CGFloat(step) / 32, u = 1 - t
                let weights = [u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t]
                let point = weights.enumerated().reduce(CGPoint.zero) { sum, weight in
                    CGPoint(x: sum.x + weight.element * controls[first + weight.offset].x,
                            y: sum.y + weight.element * controls[first + weight.offset].y)
                }
                // Each end of a side keeps to its half of the row.
                result.append(CGPoint(x: min(max(0, point.x), size.width / 2), y: min(max(0, point.y), size.height / 2)))
            }
        }
        return result.reversed()
    }

    // The outline of `rect` with the given corners rounded and the others square.
    static func outline(_ rect: CGRect, corners: UIRectCorner) -> CGPath {
        let path = CGMutablePath()
        let rounded = corners.isEmpty ? [] : curve(rect.size)
        // In drawing order, with whether the outline reaches the corner along its top or bottom edge.
        let order: [(corner: UIRectCorner, right: Bool, bottom: Bool, alongEdgeFirst: Bool)] = [
            (.topLeft, false, false, false), (.topRight, true, false, true),
            (.bottomRight, true, true, false), (.bottomLeft, false, true, true)]
        for entry in order {
            let points = corners.contains(entry.corner) ? rounded : [.zero]
            for inward in entry.alongEdgeFirst ? points : points.reversed() {
                let point = CGPoint(x: entry.right ? rect.maxX - inward.x : rect.minX + inward.x,
                                    y: entry.bottom ? rect.maxY - inward.y : rect.minY + inward.y)
                if path.isEmpty { path.move(to: point) } else { path.addLine(to: point) }
            }
        }
        path.closeSubpath()
        return path
    }
}

@MainActor private struct ListCell {
    let layout: ViewLayout
    let frame: CGRect
    let content: CGRect
    // The corners of its section's card that this row holds.
    var corners: UIRectCorner = []
    // The backing of a removed row: it stays in the tree and paints nothing.
    var retired = false
}

internal nonisolated struct ListLayoutView<Content: View>: View, LayoutView {
    let content: Content
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if environment[RefreshHandlerKey.self] != nil { engine.navigationScreen?.refreshesList = true }
        if node.listScroll?.hasLaidOut != true { engine.navigationScreen?.hasUnrealizedList = true }
        let updatePosition = engine.updatePosition
        let prior = engine.isBuildingList
        let discovering = engine.isDiscoveringListRows
        engine.isBuildingList = true
        engine.isDiscoveringListRows = true
        let content = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        engine.isDiscoveringListRows = discovering
        engine.isBuildingList = prior
        engine.appendListUpdates(engine.takeUpdates(from: updatePosition))
        let appearance = environment[ListAppearanceKey.self]
        return ViewLayout(count: 1, isScrollingList: true, sizing: { offer in
            CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height))
        }, draw: { rect, _ in
            guard let host = engine.host, !HiddenLayout.active else { return [:] }
            var safe = engine.navigationRegion?.insets ?? host.safeAreaInsets
            let area = engine.safeArea(of: host)
            if area.keyboard > area.container.bottom { safe.bottom = area.insets(endingAt: rect.maxY).bottom }
            let bounds = area.frame
            let top = rect.minY <= bounds.minY + safe.top ? safe.top : 0
            let bottom = rect.maxY >= bounds.maxY - safe.bottom ? safe.bottom : 0
            let viewport = CGRect(x: rect.minX, y: rect.minY - top, width: rect.width, height: rect.height + top + bottom)
            let scroll = node.listScroll ?? ListScrollContainer(frame: .zero)
            node.listScroll = scroll
            scroll.engine = engine
            scroll.refreshAction = environment[RefreshHandlerKey.self]
            scroll.updating = true
            defer { scroll.updating = false }
            let destination = engine.navigationRegion == nil ? host : engine.drawingView ?? host
            let wrapper = ListDecoration(frame: destination.convert(viewport, from: host.window))
            destination.addSubview(wrapper)
            engine.listContainers.append(wrapper)
            wrapper.addSubview(scroll)
            scroll.frame = wrapper.bounds
            let presentsSearch = engine.navigationScreen?.search?.session.active == true
            // A list at its top stays there when presenting or ending search moves the top inset.
            let followsTop = scroll.hasLaidOut && scroll.presentsSearch != presentsSearch
                && scroll.contentOffset.y == -scroll.insets.top
            scroll.presentsSearch = presentsSearch
            scroll.insets = UIEdgeInsets(top: top, left: 0, bottom: bottom, right: 0)
            if followsTop { scroll.contentOffset = CGPoint(x: 0, y: -top) }
            if engine.navigationScreen?.defersSearchRowPresentation == true && !scroll.hasLaidOut {
                engine.invalidate()
                return [:]
            }
            scroll.usesScreenIndicatorClearance = viewport.maxX >= bounds.maxX && engine.navigationScreen?.search == nil
            scroll.carriesTitle = engine.navigationRegion?.title != nil
            let overscroll = scroll.keptOverscroll
            if scroll.hasLaidOut {
                let maximum = max(-top, scroll.contentSize.height - viewport.height + bottom)
                scroll.contentOffset = CGPoint(x: 0, y: min(maximum, max(-top, scroll.contentOffset.y)))
            }

            let scale = UIScreen.main.scale
            func ceilPixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded(.up) / scale }
            func alignPixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
            @MainActor func contentSize(_ layout: ViewLayout, proposal: CGSize) -> CGSize {
                let offered = layout.size(proposal)
                let intrinsic = layout.size(CGSize(width: proposal.width, height: CGFloat.nan))
                return intrinsic.height > offered.height ? intrinsic : offered
            }
            let margin: CGFloat = appearance == .insetGrouped ? 16 : 0
            let leading = margin + 16
            let grouped = appearance == .grouped
            let plain = appearance == .plain
            let width = max(0, viewport.width - 2 * leading)
            let fill = environment.resolved(plain ? .systemBackground : .systemGroupedBackground)
            let rowColor = environment.resolved(plain ? .systemBackground : .secondarySystemGroupedBackground)
            let separatorColor = environment.resolved(.separator)
            var sections: [(header: ViewLayout?, rows: [ViewLayout])] = []
            var pending: [ViewLayout] = []
            func flush() {
                if !pending.isEmpty { sections.append((nil, pending)); pending = [] }
            }
            func collect(_ entries: [ListEntry]) {
                for entry in entries {
                    switch entry {
                    case let .row(row): pending.append(row)
                    case let .section(header, rows):
                        flush()
                        var sectionRows: [ViewLayout] = []
                        func appendRows(_ entries: [ListEntry]) {
                            for item in entries {
                                switch item {
                                case let .row(row): sectionRows.append(row)
                                case let .section(header, children):
                                    if header.count > 0 { sectionRows.append(header) }
                                    appendRows(children)
                                }
                            }
                        }
                        appendRows(rows)
                        if header.count > 0 || !sectionRows.isEmpty { sections.append((header.count > 0 ? header : nil, sectionRows)) }
                    }
                }
                flush()
            }
            collect(content.rows)
            // An unmeasured insertion above the viewport uses the minimum
            // estimate rather than the measured height at its leading visible row.
            let dataRows = sections.flatMap(\.rows)
            if let mount = engine.navigationMount {
                // The first rows of a list that was empty under a presented field compact its image.
                if dataRows.isEmpty {
                    let underField = engine.navigationScreen?.search != nil && mount.searchView.superview != nil
                    scroll.emptyUnderField = underField ? mount.presentation : nil
                } else {
                    if !scroll.hasHadRows && scroll.emptyUnderField == mount.presentation
                        && mount.presentsRootScreen && engine.navigationRegion?.hasLargeTitle == true {
                        mount.searchView.capsule.useCompactMagnifier()
                    }
                    scroll.hasHadRows = true
                }
            }
            let previousIDs = Set(scroll.dataRowOrder)
            let firstVisible = scroll.dataRowOrder.first {
                guard let frame = scroll.dataRowFrames[$0] else { return false }
                return frame.maxY > scroll.contentOffset.y
            }.flatMap { scroll.dataRowFrames[$0] }
            var estimateAdjustment: CGFloat = 0
            for (index, row) in dataRows.enumerated() {
                guard let id = row.rowIdentity, row.deferredRow != nil,
                      !previousIDs.contains(id), index < scroll.dataRowOrder.count,
                      let oldFrame = scroll.dataRowFrames[scroll.dataRowOrder[index]],
                      oldFrame.maxY <= scroll.contentOffset.y else { continue }
                estimateAdjustment += 52 - (firstVisible?.height ?? oldFrame.height)
            }
            if estimateAdjustment != 0 {
                scroll.contentOffset.y += estimateAdjustment
                scroll.updateIndicator(for: scroll.contentOffset)
            }
            var dataFrames: [ObjectIdentifier: CGRect] = [:]
            var rows: [ListCell] = []
            var headers: [ListCell] = []
            var lines: [CGRect] = []
            var starts: [CGFloat] = []
            let offset = scroll.hasLaidOut ? scroll.contentOffset.y : -top
            let viewportEnd = offset + viewport.height
            var deferredUpdates: [[() -> Void]] = []
            var y: CGFloat = 0
            var headerGrowth: CGFloat = 0
            for (index, section) in sections.enumerated() {
                var sectionHeaderGrowth: CGFloat = 0
                if section.header != nil { y += plain ? 22 : index > 0 ? 17.5 : 0 }
                starts.append(alignPixel(y))
                if var header = section.header {
                    let proposal = CGSize(width: width, height: 8)
                    var size: CGSize
                    if let deferred = header.deferredRow {
                        let headerNode = deferred.node
                        let estimate = headerNode.listMeasuredSize ?? .zero
                        let estimatedHeight = headerNode.listMeasuredSize == nil ? ceilPixel(17.5) : ceilPixel(max(28, estimate.height + 20))
                        if y < viewportEnd && y + estimatedHeight > offset {
                            let position = engine.updatePosition
                            let prior = engine.isBuildingList
                            engine.isBuildingList = true
                            header = deferred.build()
                            engine.isBuildingList = prior
                            header.rowIdentity = section.header?.rowIdentity
                            deferredUpdates.append(engine.takeUpdates(from: position))
                            size = contentSize(header, proposal: proposal)
                            if headerNode.listMeasuredSize == nil {
                                sectionHeaderGrowth = max(0, ceilPixel(max(28, size.height + 20)) - estimatedHeight)
                                headerGrowth += sectionHeaderGrowth
                            }
                            headerNode.listMeasuredSize = size
                        } else {
                            size = estimate
                        }
                        if header.deferredRow != nil {
                            y += estimatedHeight
                        }
                    } else {
                        size = contentSize(header, proposal: proposal)
                    }
                    if header.deferredRow == nil {
                        let height = ceilPixel(max(28, size.height + 20))
                        let alignedY = alignPixel(y)
                        let frame = CGRect(x: margin, y: alignedY, width: max(0, viewport.width - 2 * margin), height: height)
                        headers.append(ListCell(layout: header, frame: frame, content: CGRect(x: leading, y: alignedY + (height - size.height)/2, width: size.width, height: size.height)))
                        y += height
                    }
                } else if !plain && (index != 0 || engine.navigationRegion?.hasLargeTitle != true) { y += 35 }
                if grouped && !section.rows.isEmpty { lines.append(CGRect(x: 0, y: alignPixel(y), width: viewport.width, height: 1)) }
                for (rowIndex, entry) in section.rows.enumerated() {
                    let proposal = CGSize(width: width, height: 22)
                    var row = entry
                    var size: CGSize
                    if let deferred = entry.deferredRow {
                        let rowNode = deferred.node
                        let estimate = rowNode.listMeasuredSize ?? proposal
                        let estimatedHeight = ceilPixel(max(52, estimate.height + 30))
                        if y < viewportEnd && y + estimatedHeight > offset {
                            let position = engine.updatePosition
                            let prior = engine.isBuildingList
                            engine.isBuildingList = true
                            row = deferred.build()
                            engine.isBuildingList = prior
                            row.rowIdentity = entry.rowIdentity
                            deferredUpdates.append(engine.takeUpdates(from: position))
                            size = contentSize(row, proposal: proposal)
                            rowNode.listMeasuredSize = size
                            rowNode.listRowVisible = true
                        } else {
                            if rowNode.listRowVisible { rowNode.leaveListViewport() }
                            rowNode.listRowVisible = false
                            if rowNode.listMeasuredSize == nil && y >= viewportEnd && y - headerGrowth < viewportEnd {
                                let prior = engine.isBuildingList
                                engine.isBuildingList = true
                                engine.isMeasuringListRow = true
                                size = contentSize(deferred.build(), proposal: proposal)
                                engine.isMeasuringListRow = false
                                engine.isBuildingList = prior
                                rowNode.listMeasuredSize = size
                                // The prefetched backing keeps its estimated geometry
                                // until it is laid out in the visible viewport.
                                let growth = scroll.hasLaidOut ? headerGrowth : sectionHeaderGrowth
                                rowNode.listMeasuredFrame = CGRect(x: margin, y: alignPixel(y - growth),
                                    width: max(0, viewport.width - 2 * margin), height: estimatedHeight)
                            } else {
                                size = estimate
                            }
                        }
                    } else {
                        size = contentSize(row, proposal: proposal)
                    }
                    let height = ceilPixel(max(52, size.height + 30))
                    let alignedY = alignPixel(y)
                    let frame = CGRect(x: margin, y: alignedY, width: max(0, viewport.width - 2 * margin), height: height)
                    let x = leading + min(0, (width - size.width)/2)
                    var corners: UIRectCorner = []
                    if rowIndex == 0 { corners.formUnion([.topLeft, .topRight]) }
                    if rowIndex == section.rows.count - 1 { corners.formUnion([.bottomLeft, .bottomRight]) }
                    if let id = entry.rowIdentity { dataFrames[id] = frame }
                    if row.deferredRow == nil {
                        entry.deferredRow?.node.listMeasuredFrame = frame
                        rows.append(ListCell(layout: row, frame: frame, content: CGRect(x: x, y: alignedY + (height - size.height)/2, width: size.width, height: size.height), corners: corners))
                    } else if let cached = row.deferredRow?.node.listMeasuredFrame {
                        rows.append(ListCell(layout: row, frame: cached, content: .zero, corners: corners))
                    }
                    y += height
                    if rowIndex < section.rows.count - 1 {
                        lines.append(CGRect(x: leading, y: alignPixel(y) - 1, width: width, height: 1))
                    } else if grouped {
                        lines.append(CGRect(x: 0, y: alignPixel(y) - 1, width: viewport.width, height: 1))
                    } else if plain {
                        lines.append(CGRect(x: leading, y: alignPixel(y) - 1, width: width, height: 1))
                    }
                }
            }
            scroll.dataRowOrder = dataRows.compactMap(\.rowIdentity)
            scroll.dataRowFrames = dataFrames
            for actions in deferredUpdates.reversed() { engine.appendListUpdates(actions) }
            let height = sections.isEmpty ? 0 : y + 20
            scroll.contentSize = CGSize(width: viewport.width, height: height)
            if !scroll.hasLaidOut {
                scroll.installedUnderExpandedTitle = engine.navigationRegion?.replacesNonScrollingTitle == true
                scroll.contentOffset = CGPoint(x: 0, y: -top)
                scroll.hasLaidOut = true
            }
            // A new content size clamps in UIScrollView.
            if let overscroll { scroll.contentOffset.y = overscroll }
            scroll.settleTitle()
            scroll.backgroundColor = sections.isEmpty ? environment.resolved(.systemBackground) : fill
            for child in scroll.subviews { child.removeFromSuperview() }
            @MainActor func decoration(_ frame: CGRect, on parent: UIView, color: UIColor? = nil) -> UIView {
                let view = ListDecoration(frame: frame)
                view.backgroundColor = color
                parent.addSubview(view)
                return view
            }
            for index in starts.indices {
                let start = index == 0 ? -2 * viewport.height : starts[index]
                let end = index + 1 < starts.count ? starts[index + 1] : height + 2 * viewport.height
                _ = decoration(CGRect(x: -margin, y: start, width: viewport.width + 2 * margin, height: end - start), on: scroll, color: fill)
            }
            var preferences: Preferences = [:]
            var identifiedPreferences: [ObjectIdentifier: Preferences] = [:]
            var currentOrder: [ObjectIdentifier] = []
            let visible = CGRect(origin: scroll.contentOffset, size: viewport.size)
            var textLeadingForSeparator: [CGFloat: CGFloat] = [:]
            let rtl = environment.layoutDirection == .rightToLeft
            @MainActor func render(_ cell: ListCell, header: Bool) {
                let container = decoration(cell.frame, on: scroll)
                // A removed row keeps its cell, hidden (search_transition_binding_update).
                container.isHidden = cell.retired
                if appearance == .insetGrouped && !header && cell.frame.intersects(visible) {
                    // A card cuts what its rows draw, at its sides and its rounded ends (List memo).
                    // A row out of sight draws no content and needs no clip.
                    nashiSetLayerClipPath(container.layer, SectionCardCorner.outline(container.bounds, corners: cell.corners))
                }
                if !header {
                    let backing = decoration(container.bounds, on: container)
                    let white = UIView(frame: backing.bounds)
                    white.backgroundColor = rowColor
                    backing.addSubview(white)
                }
                let body = decoration(container.bounds, on: container)
                let drawing = decoration(body.bounds, on: body)
                guard cell.layout.count > 0, cell.frame.intersects(visible), cell.layout.deferredRow == nil else { return }
                let previousDrawingView = engine.drawingView
                let previousTextRecorder = engine.recordRowTextFrame
                engine.drawingView = drawing
                var firstText: CGRect?
                engine.recordRowTextFrame = header ? nil : { frame in
                    if firstText == nil { firstText = frame }
                }
                defer {
                    engine.drawingView = previousDrawingView
                    engine.recordRowTextFrame = previousTextRecorder
                }
                let global = cell.content.offsetBy(dx: viewport.minX - scroll.contentOffset.x, dy: viewport.minY - scroll.contentOffset.y)
                let values = cell.layout.render(in: global)
                if let firstText {
                    let edge = rtl ? firstText.maxX : firstText.minX
                    textLeadingForSeparator[alignPixel(cell.frame.maxY) - 1] = edge - viewport.minX + scroll.contentOffset.x
                }
                if let identity = cell.layout.rowIdentity {
                    currentOrder.append(identity)
                    identifiedPreferences[identity] = values
                } else {
                    merge(&preferences, values)
                }
            }
            let activeIDs = Set(rows.compactMap { $0.layout.rowIdentity })
            let dataIDs = Set(scroll.dataRowOrder)
            let removed = scroll.mountedRowOrder.filter { !dataIDs.contains($0) && !activeIDs.contains($0) }
            let newBackings = activeIDs.subtracting(scroll.mountedRowOrder).count
            for id in removed.prefix(newBackings) { scroll.backingFrames.removeValue(forKey: id) }
            for id in removed.dropFirst(newBackings) {
                if let frame = scroll.backingFrames[id] {
                    rows.append(ListCell(layout: ViewLayout(rowIdentity: id), frame: frame, content: .zero, retired: true))
                }
            }
            for row in rows {
                if let id = row.layout.rowIdentity { scroll.backingFrames[id] = row.frame }
            }
            let ids = rows.compactMap { $0.layout.rowIdentity }
            let idSet = Set(ids)
            let visibleIDs = Set(rows.filter { $0.layout.count > 0 && $0.layout.deferredRow == nil && $0.frame.intersects(visible) }.compactMap { $0.layout.rowIdentity })
            let newlyVisible = visibleIDs.subtracting(scroll.visibleRowIDs)
            let scrolled = scroll.scrollRevision != scroll.renderedScrollRevision
            let reattaching = scrolled && scroll.visibleRowIDs.isDisjoint(with: visibleIDs)
            let retained = scroll.mountedRowOrder.filter { idSet.contains($0) && !(reattaching && newlyVisible.contains($0)) }
            let retainedSet = Set(retained)
            let rowOrder = retained + ids.filter { !retainedSet.contains($0) }
            scroll.mountedRowOrder = rowOrder
            scroll.visibleRowIDs = visibleIDs
            scroll.renderedScrollRevision = scroll.scrollRevision
            let order = Dictionary(rowOrder.enumerated().map { ($0.element, $0.offset) }, uniquingKeysWith: { first, _ in first })
            let orderedRows = rows.sorted { lhs, rhs in
                let left = lhs.layout.rowIdentity.flatMap { order[$0] } ?? Int.max
                let right = rhs.layout.rowIdentity.flatMap { order[$0] } ?? Int.max
                return left < right
            }
            for row in orderedRows { render(row, header: false) }
            for var line in lines where line.intersects(visible) {
                // The inter-row separator follows the first text's leading edge;
                // rows without text keep the default inset. Section boundaries span the list.
                if line.minX > 0, let edge = textLeadingForSeparator[line.minY], edge.isFinite {
                    let aligned = min(line.maxX, max(line.minX, edge))
                    if rtl {
                        line.size.width = aligned - line.minX
                    } else {
                        let end = line.maxX
                        line.origin.x = aligned
                        line.size.width = end - aligned
                    }
                }
                _ = decoration(line, on: scroll, color: separatorColor)
            }
            for header in headers { render(header, header: true) }
            if let region = engine.navigationRegion, region.hasLargeTitle, let title = region.title {
                // The expanded title scrolls with the list, while the inline title remains in the bar.
                let font = UIFont.systemFont(ofSize: 34, weight: .bold)
                let width = min(max(0, viewport.width - 32), ceilPixel((title as NSString).size(withAttributes: [.font: font]).width))
                let titleBlock = ListDecoration(frame: CGRect(x: 0, y: -52, width: viewport.width, height: 52))
                let label = nashiMakeNavigationLabel(CGRect(x: 16, y: 11 / 3, width: width, height: 122 / 3))
                label.text = title
                label.font = font
                label.backgroundColor = .clear
                label.isUserInteractionEnabled = false
                // A pushed screen's scrolling title reads as static text as well as a header.
                if region.isPushed { label.accessibilityTraits = [.header, .staticText] }
                titleBlock.addSubview(label)
                titleBlock.alpha = scroll.titleCollapsed ? 0 : 1
                scroll.addSubview(titleBlock)
                if scroll.contentOffset.y > -top, !HiddenLayout.active, let ground = scroll.backgroundColor {
                    engine.navigationMount?.scrolledContent = (scroll.titleCollapsed, ground)
                }
            }
            let previous = scroll.preferenceOrder.filter { identifiedPreferences[$0] != nil }
            scroll.preferenceOrder = previous + currentOrder.filter { !previous.contains($0) }
            var ordered: Preferences = [:]
            for id in scroll.preferenceOrder {
                if let value = identifiedPreferences[id] { merge(&ordered, value) }
            }
            merge(&ordered, preferences)
            preferences = ordered
            if let region = engine.navigationRegion, engine.navigationMount?.bar.superview != nil || presentsSearch {
                let material = ListDecoration(frame: scroll.bounds)
                material.isUserInteractionEnabled = false
                scroll.addSubview(material)
                let scrollable = scroll.contentSize.height + top + bottom > viewport.height
                // On the stack's first screen a toolbar item shows the upper image of a short list;
                // elsewhere a list that replaced the screen's content shows it.
                let isFirstScreen = engine.navigationMount.map { $0.presentsRootScreen && $0.presentation == 1 } ?? false
                let shortListImage = region.title != nil && (isFirstScreen
                    ? engine.navigationScreen?.hasToolbarItem == true
                    : scroll.installedUnderExpandedTitle)
                if !presentsSearch {
                    addNavigationMaterial(to: material, height: 170.8, atBottom: false, includesImage: scrollable || shortListImage)
                }
                if engine.navigationScreen?.search != nil {
                    // The region starts 64.8 points above the field's capsule. At rest it ends with
                    // the screen; under a presented field it ends 64.8 points below the keyboard's top.
                    let top = viewport.height - region.insets.bottom - 54.8
                    let height = presentsSearch ? NavigationSearchView.presentedSpan + 2 * 64.8 : region.insets.bottom + 54.8
                    addNavigationMaterial(to: material, height: height, atBottom: true, includesImage: true, top: top)
                }
            }
            if scroll.refreshAction != nil {
                let presentation = scroll.refreshPresentation
                scroll.refreshControl = presentation.control
                if presentation.control.superview !== presentation.view {
                    presentation.view.addSubview(presentation.control)
                }
                if let bar = engine.navigationMount?.bar {
                    presentation.layout(width: bar.bounds.width, y: 54)
                    bar.installRefreshControl(presentation.view)
                } else {
                    presentation.layout(width: viewport.width, y: scroll.contentOffset.y + top - 60)
                    scroll.addSubview(presentation.view)
                }
            } else if scroll.refreshControl != nil {
                scroll.refreshPresentation.view.removeFromSuperview()
                scroll.refreshControl = nil
            }
            scroll.collapsibleTitle = !presentsSearch && engine.navigationRegion?.hasLargeTitle == true ? 52 : 0
            scroll.reviseIndicator()
            // A searchable large-title list has a collapsible 52-point title track.
            // The resting indicator has the track's length less its two 3-point margins.
            let titleTrack: CGFloat = engine.navigationScreen?.search != nil && engine.navigationRegion?.hasLargeTitle == true ? 52 : 0
            let initialLength = max(7, titleTrack - 6)
            let initialIndicator = CGRect(x: viewport.width - 6,
                y: viewport.height - scroll.indicatorBottomExclusion - 3 - initialLength, width: 3, height: initialLength)
            let indicatorFrame = (scroll.indicatorFrame ?? initialIndicator).offsetBy(dx: 0, dy: scroll.contentOffset.y)
            let indicator = decoration(indicatorFrame, on: scroll)
            indicator.alpha = 0
            let thumb = UIView(frame: indicator.bounds)
            thumb.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.35)
            thumb.layer.cornerRadius = 1.5
            indicator.addSubview(thumb)
            return preferences
        })
    }
}

/// A shape in a button's label is all that takes a tint so far.
@MainActor private func requireNoTint(_ environment: EnvironmentValues) {
    guard environment.tint == nil else { nashiUnimplemented("View.tint(_:)") }
}

/// How a shape view paints its path. A color without a value is one that has no resolution yet.
private struct ShapePaint {
    let operation: ShapeOperation
    let color: UIColor?
}

private func interfaceStyle(_ environment: EnvironmentValues) -> UITraitCollection {
    UITraitCollection(userInterfaceStyle: environment.colorScheme == .dark ? .dark : .light)
}

/// `paint` is nil for a style that has no drawing.
@MainActor private func shapeLayout(_ shape: any Shape, engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int, paint: ShapePaint?, api: String) -> ViewLayout {
    ViewLayout(count: 1, draw: { rect, _ in
        let scale = UIScreen.main.scale
        let width = (rect.width * scale).rounded(.toNearestOrEven) / scale
        let height = (rect.height * scale).rounded(.toNearestOrEven) / scale
        let pathRect = CGRect(x: 0, y: 0, width: width, height: height)
        if node.shapePathInput?.revision != revision || node.shapePathInput?.rect != pathRect {
            node.shapePathInput = (revision, pathRect, shape.path(in: pathRect))
        }
        guard !HiddenLayout.active else { return [:] }
        guard let paint else { nashiUnimplemented(api) }
        var path = node.shapePathInput!.path
        if environment.layoutDirection == .rightToLeft { path = path.mirrored(width: width) }
        engine.drawShape(path, paint: paint, at: rect.origin)
        return [:]
    })
}

/// A shape without a fill or a stroke takes the foreground color (Shapes D13), which in the label of
/// an enabled button is the tint (Shapes `pixels_button_foreground`).
@MainActor private func foregroundPaint(_ environment: EnvironmentValues) -> ShapePaint {
    var color: UIColor? = environment.foregroundColor()
    if environment.isButtonLabel && environment.isEnabled {
        // A tint without a value is a color that has no resolution yet.
        let tint = environment.tint.map(\.color) ?? UIColor.systemBlue
        color = tint?.resolvedColor(with: interfaceStyle(environment))
    }
    return ShapePaint(operation: .fill(FillStyle()), color: color)
}

internal nonisolated struct DefaultShapeBody<S: Shape>: View, LayoutView {
    let shape: S
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        shapeLayout(shape, engine: engine, node: node, environment: environment, revision: revision, paint: foregroundPaint(environment), api: "Shape.body")
    }
}

internal nonisolated struct PaintedShape<S: Shape, Paint: ShapeStyle>: View, LayoutView, InitialInputRefresh {
    let shape: S
    let paint: Paint
    let fill: FillStyle?
    let stroke: StrokeStyle?
    fileprivate var requiresInitialRefresh: Bool {
        stroke != nil || shape is RoundedRectangle || shape is Path
    }
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let operation = stroke.map { ShapeOperation.stroke($0) } ?? .fill(fill!)
        // A style that is no color, a hierarchical one among them, has no paint and traps when drawn.
        let painted = (paint as? Color).map {
            ShapePaint(operation: operation, color: $0.color.map(environment.resolved))
        }
        return shapeLayout(shape, engine: engine, node: node, environment: environment, revision: revision, paint: painted, api: operation.api)
    }
}

internal nonisolated struct ContentShapeLayoutView<Content: View, S: Shape>: View, LayoutView {
    let content: Content
    let shape: S
    let eoFill: Bool
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        func wrap(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.hitShape = { rect in shape.path(in: CGRect(origin: .zero, size: rect.size)) }
            result.hitEvenOdd = eoFill
            result.draw = { rect, proposal in
                let start = engine.tapRegions.count
                let preferences = layout.draw(rect, proposal)
                guard start < engine.tapRegions.count else { return preferences }
                let path = shape.path(in: CGRect(origin: .zero, size: rect.size))
                for index in start..<engine.tapRegions.count {
                    engine.tapRegions[index].masks.append(.init(rect: rect, path: path, evenOdd: eoFill))
                }
                return preferences
            }
            return result
        }
        var result = wrap(child)
        result.members = child.members?.map(wrap)
        return result
    }
}

// Form control measurements are from the FormControls layout probes.
// The recorded trees show each control in a private view of its layout size.
@MainActor private final class FormControlContainer: UIView {}

private struct PickerOption {
    let title: String
    var tag: Any? = nil
    var includeOptional = true
}

private protocol PickerOptional {
    static var wrappedType: Any.Type { get }
}
extension Optional: PickerOptional {
    fileprivate static var wrappedType: Any.Type { Wrapped.self }
}

private enum SegmentedPickerStyleKey: EnvironmentKey {
    static let defaultValue = false
}

internal nonisolated struct PickerStyleLayoutView<Content: View, Style: PickerStyle>: View, LayoutView {
    let content: Content
    let style: Style
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var next = environment
        next[SegmentedPickerStyleKey.self] = style is SegmentedPickerStyle
        return engine.build(content, node: node.child(0), environment: next, revision: revision)
    }
}

internal nonisolated struct TagLayoutView<Content: View, Tag: Hashable>: View, LayoutView {
    let content: Content
    let tag: Tag
    let includeOptional: Bool
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        for index in result.options.indices {
            result.options[index].tag = tag as Any
            result.options[index].includeOptional = includeOptional
        }
        return result
    }
}

private func formWidth(_ offer: CGFloat, ideal: CGFloat) -> CGFloat {
    offer.isNaN || offer == .greatestFiniteMagnitude ? ideal : max(0, offer)
}

// Internal Swift ABI entry points defined in UIKit/UIControl.swift.
@_silgen_name("_NashiConfigureHostedSwitch")
@MainActor
private func nashiConfigureHostedSwitch(_ control: UISwitch)

@_silgen_name("_NashiSetSegments")
@MainActor
private func nashiSetSegments(_ control: UISegmentedControl, _ titles: [String], _ frames: [CGRect])

@_silgen_name("_NashiDrawDarkSegments")
@MainActor
private func nashiDrawDarkSegments(_ control: UISegmentedControl)

@MainActor private func formPart(in parent: UIView, frame: CGRect, color: UIColor? = nil, radius: CGFloat = 0) -> UIView {
    let part = UIView(frame: frame)
    part.backgroundColor = color
    part.layer.cornerRadius = radius
    parent.addSubview(part)
    return part
}

/// `drawn` paints the white thumb in a layer, so that the views are those of either style; only the
/// dark style's recordings have been followed so far (SwiftUI/Appearance/dark_toggle_slider_points).
@MainActor private func formThumb(in parent: UIView, frame: CGRect, tint: UIColor? = nil, drawn: Bool = false) {
    let container = formPart(in: parent, frame: frame)
    container.tintColor = tint
    _ = formPart(in: container, frame: container.bounds, color: .white, radius: .nan)
    guard drawn, container.bounds.width > 0, container.bounds.height > 0 else { return }
    let thumb = CALayer()
    thumb.frame = container.bounds
    thumb.cornerRadius = container.bounds.height / 2
    thumb.backgroundColor = UIColor.white.cgColor
    container.layer.addSublayer(thumb)
}

extension Divider: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let vertical = dividerAxis.value == true
        let pixel = 1 / UIScreen.main.scale
        return ViewLayout(count: 1, sizing: { offer in
            vertical ? CGSize(width: pixel, height: idealDimension(offer.height)) : CGSize(width: idealDimension(offer.width), height: pixel)
        }, draw: { rect, _ in
            // The dark color is SwiftUI/Appearance/dark_lines_grounds_points over black.
            guard environment.colorScheme == .dark else {
                engine.drawColor(.gray, in: rect)
                return [:]
            }
            // The recorded line covers one whole pixel.
            var line = rect
            let scale = UIScreen.main.scale
            line.origin = CGPoint(x: (rect.minX * scale).rounded() / scale, y: (rect.minY * scale).rounded() / scale)
            engine.drawColor(UIColor(red: 84.0 / 255, green: 84.0 / 255, blue: 88.0 / 255, alpha: 0.6), in: line)
            return [:]
        })
    }
}

extension Toggle: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        requireNoTint(environment)
        let value = EvaluationContext.evaluate(on: node) { isOn.wrappedValue }
        var label = engine.build(label, node: node.child(0), environment: environment, revision: revision)
        if let members = label.members {
            label = stackLayout(members, axis: false, spacing: nil, alignment: .leading, environment: environment)
        }
        let reserved: CGFloat = 69
        func labelSize(_ offer: CGSize) -> CGSize {
            label.size(CGSize(width: offer.width.isNaN ? .nan : max(0, offer.width - reserved), height: offer.height))
        }
        return ViewLayout(count: 1, sizing: { offer in
            let measured = labelSize(offer)
            return CGSize(width: max(reserved + measured.width, formWidth(offer.width, ideal: 0)), height: max(28, measured.height))
        }, draw: { rect, _ in
            let size = labelSize(rect.size)
            let labelRect = placed(size, in: rect, alignment: .leading, environment: environment)
            guard !HiddenLayout.active else { return label.render(in: labelRect) }
            let slot = placed(CGSize(width: 61, height: 28), in: rect, alignment: .trailing, environment: environment)
            let controlRect = CGRect(origin: slot.origin, size: CGSize(width: 63, height: 28))
            let control = node.hostedSwitch ?? UISwitch(frame: .zero)
            node.hostedSwitch = control
            for subview in control.subviews { subview.removeFromSuperview() }
            control.isOn = value
            control.isEnabled = environment.isEnabled
            nashiConfigureHostedSwitch(control)
            // A write before the first frame is shown, as in onAppear, is not a change of the switch.
            let mountRender = node.switchMountRender ?? engine.renderCount
            node.switchMountRender = mountRender
            if let previous = node.previousSwitchValue, previous != value, mountRender != engine.renderCount {
                node.switchHasChanged = true
            }
            node.previousSwitchValue = value
            let bounds = CGRect(origin: .zero, size: controlRect.size)
            let dark = environment.colorScheme == .dark
            let gray = dark ? environment.resolved(.tertiaryLabel)
                : UIColor(red: 60.0 / 255, green: 60.0 / 255, blue: 67.0 / 255, alpha: 76.0 / 255)
            let green = dark ? environment.resolved(.systemGreen)
                : UIColor(red: 52.0 / 255, green: 199.0 / 255, blue: 89.0 / 255, alpha: 1)
            _ = formPart(in: control, frame: bounds, color: gray, radius: 14)
            let overlay = formPart(in: control, frame: bounds, color: value && !node.switchHasChanged ? green : nil, radius: 14)
            let fill = UIImageView(frame: CGRect(x: value ? 0 : -9 * bounds.width, y: 0, width: 10 * bounds.width, height: 31))
            fill.isHidden = !node.switchHasChanged
            overlay.addSubview(fill)
            let symbols = formPart(in: overlay, frame: bounds)
            let off = UIImageView(frame: CGRect(x: 48, y: 14, width: 0, height: 0))
            off.tintColor = UIColor(white: 0.7, alpha: 1)
            off.alpha = value ? 0 : 1
            symbols.addSubview(off)
            let on = UIImageView(frame: CGRect(x: 15, y: 14, width: 0, height: 0))
            on.tintColor = .white
            on.alpha = value ? 1 : 0
            symbols.addSubview(on)
            formThumb(in: control, frame: CGRect(x: value ? 24 : 2, y: 2, width: 37, height: 24), tint: value ? green : gray, drawn: dark)
            engine.drawControl(control, in: slot, overhang: CGSize(width: 2, height: 0))
            if control.isEnabled {
                engine.tapRegions.append(.init(node: ObjectIdentifier(node), rect: controlRect, count: 1, action: .button {
                    isOn.wrappedValue.toggle()
                    engine.invalidate()
                }))
            }
            return label.render(in: labelRect)
        })
    }
}

private struct FormDragRegion {
    let thumb: CGRect
    let editing: (Bool) -> Void
    let move: (CGPoint) -> Void
}

extension Slider: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        requireNoTint(environment)
        let fraction = EvaluationContext.evaluate(on: node) { readFraction() }
        return ViewLayout(count: 1, sizing: { CGSize(width: formWidth($0.width, ideal: 0), height: 31) }, draw: { rect, _ in
            guard !HiddenLayout.active else { return [:] }
            let slider = UISlider(frame: .zero)
            slider.value = Float(fraction)
            // docs/spec/UIKit/AccessibilityBasics.md, D2: the hosted slider is no element.
            slider.isAccessibilityElement = false
            engine.drawControl(slider, in: rect)
            // The 37-point thumb keeps its size in a narrower slider: its travel is then negative.
            let inset: CGFloat = 18.5
            let offset = (rect.width - 2 * inset) * fraction
            let travel = max(0, rect.width - 2 * inset)
            let thumb = CGRect(x: rect.minX + offset, y: rect.midY - 12, width: 2 * inset, height: 24)
            _ = formPart(in: slider, frame: CGRect(x: 0, y: 21.5, width: rect.width, height: 3))
            let radius: CGFloat = rect.width > 0 ? 3 : 0
            let track = formPart(in: slider, frame: CGRect(x: 0, y: 12.5, width: rect.width, height: 6), radius: radius)
            _ = formPart(in: track, frame: track.bounds, color: environment.colorScheme == .dark
                ? UIColor(white: 1, alpha: 0.1) : UIColor(white: 0, alpha: 0.1))
            // The filled part ends at the thumb's center, but is empty at the minimum and whole at the maximum.
            // In a slider without width it is as high as the value (FormControls slider_narrower_than_thumb).
            let filled = rect.width == 0 || fraction == 0 ? 0 : fraction == 1 ? rect.width : max(0, inset + offset)
            let filledHeight = rect.width > 0 ? 6 : 6 * fraction
            _ = formPart(in: track, frame: CGRect(x: 0, y: 6 - filledHeight, width: filled, height: filledHeight), color: environment.colorScheme == .dark
                ? environment.resolved(.tintColor) : slider.tintColor, radius: radius)
            formThumb(in: slider, frame: CGRect(x: offset.rounded(), y: 4, width: 2 * inset, height: 24),
                      drawn: environment.colorScheme == .dark)
            engine.dragRegions.append(FormDragRegion(thumb: thumb, editing: editing, move: { point in
                guard travel > 0 else { return }
                writeFraction(min(1, max(0, (point.x - rect.minX - inset) / travel)))
                engine.invalidate()
            }))
            return [:]
        })
    }
}

extension Picker: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        requireNoTint(environment)
        guard environment[SegmentedPickerStyleKey.self] else { nashiUnimplemented("Picker.body") }
        let options = engine.build(content, node: node.child(0), environment: environment, revision: revision).options
        let selectedValue = EvaluationContext.evaluate(on: node) { selection.wrappedValue }
        let tags = options.map { option -> SelectionValue? in
            guard let tag = option.tag else { return nil }
            if type(of: tag) == SelectionValue.self { return tag as? SelectionValue }
            guard option.includeOptional, let optional = SelectionValue.self as? any PickerOptional.Type,
                  type(of: tag) == optional.wrappedType else { return nil }
            return tag as? SelectionValue
        }
        let selected = tags.firstIndex { $0 == selectedValue } ?? -1
        let font = Font.footnote.resolved()
        let titleWidth = options.map { option in
            Text.measure(option.title, font: font.font, face: font.face,
                         proposal: CGSize(width: CGFloat.nan, height: CGFloat.nan), alignment: .center,
                         direction: environment.layoutDirection).width
        }.max() ?? 0
        // FormControls P1: all segments share an ideal width; short titles have a minimum.
        let ideal = max(32, (titleWidth + 20).rounded(.up))
        return ViewLayout(count: 1, sizing: { CGSize(width: formWidth($0.width, ideal: ideal * CGFloat(options.count)), height: 31) }, draw: { rect, _ in
            guard !HiddenLayout.active else { return [:] }
            let control = UISegmentedControl(frame: .zero)
            let width = options.isEmpty ? 0 : rect.width / CGFloat(options.count)
            let segments = options.indices.map { index in
                let left = (CGFloat(index) * width).rounded(.down)
                let right = index == options.count - 1 ? rect.width : (CGFloat(index + 1) * width).rounded(.down)
                return CGRect(x: left, y: 0, width: right - left, height: 32)
            }
            nashiSetSegments(control, options.map(\.title), segments)
            control.selectedSegmentIndex = selected
            control.layer.cornerRadius = 16
            // The native control is one point taller than the SwiftUI layout slot.
            engine.drawControl(control, in: rect, overhang: CGSize(width: 0, height: 1))
            _ = formPart(in: control, frame: control.bounds, radius: .nan)
            guard !options.isEmpty else { return [:] }
            var selectedFrame: CGRect?
            for index in options.indices {
                let frame = segments[index]
                let image = UIImageView(frame: frame)
                control.addSubview(image)
                let separator = UIImageView(frame: CGRect(x: frame.width, y: 0, width: 0, height: frame.height))
                separator.alpha = index == options.count - 1 ? 0 : 1
                image.addSubview(separator)
                separator.addSubview(UIImageView(frame: separator.bounds))
                // A segment narrower than both margins is marked whole (FormControls picker_narrower_than_segments).
                if index == selected {
                    let inner = frame.insetBy(dx: 2, dy: 2)
                    selectedFrame = inner.isNull ? frame : inner
                }
                let segment = frame.offsetBy(dx: rect.minX, dy: rect.minY)
                engine.tapRegions.append(.init(node: ObjectIdentifier(node.child(index + 1)), rect: segment, count: 1, action: .button {
                    guard let tag = tags[index], tag != selection.wrappedValue else { return }
                    selection.wrappedValue = tag
                    engine.invalidate()
                }))
            }
            let overlay = formPart(in: control, frame: control.bounds)
            if let selectedFrame { formThumb(in: overlay, frame: selectedFrame) }
            _ = formPart(in: overlay, frame: overlay.bounds)
            if environment.colorScheme == .dark { nashiDrawDarkSegments(control) }
            return [:]
        })
    }
}

// Screens retain identity at their path position when values of the same type change.
// Registrations come from the screens at and below that position (memo D8-D9, N7).
internal nonisolated enum NavigationTarget {
    case value(NavigationElement)
    case destination(AnyView)
}

@MainActor private struct NavigationRegistration {
    let owner: ObjectIdentifier
    let revision: Int
    let make: (NavigationElement) -> any View
}

private protocol NavigationToolbarButton {}
extension Button: NavigationToolbarButton {}

@MainActor private struct NavigationToolbarInput {
    let view: any View
    let node: ViewNode
    let environment: EnvironmentValues
    let revision: Int

    // Whether the label is evaluated again when it moves into the bar's host.
    var reevaluatesLabel: Bool { view is any NavigationToolbarButton }

    // A text alone in the bar stands 14 points inside the shape behind it, the label of another button
    // 10, an image and what is no button 4 (NavigationStack memo, "The shape behind a text button").
    func measure(_ layout: ViewLayout, width: CGFloat, alone: Bool) -> (size: CGSize, capsuleWidth: CGFloat) {
        let inset: CGFloat = layout.barButton.map { $0.isImage ? 4 : alone && $0.isText ? 14 : 10 } ?? 4
        let size = layout.size(CGSize(width: max(0, width - 32 - 2 * inset), height: 36))
        return (size, max(44, size.width + 2 * inset))
    }
}

@MainActor private struct NavigationToolbarLayout {
    let layout: ViewLayout
    let input: NavigationToolbarInput
    var node: ViewNode { input.node }
}

@MainActor private final class NavigationScreen {
    var isPushed = false
    var title: String?
    var defersRootBar = false
    var legacy = false
    var search: SearchConfiguration?
    var hasUnrealizedList = false
    var defersSearchRowPresentation = false
    var refreshesList = false
    var isVisible = true
    var hasLink = false
    var registrations: [ObjectIdentifier: NavigationRegistration] = [:]
    var toolbar: [NavigationToolbarLayout] = []
    var hasToolbarItem: Bool { toolbar.contains { $0.layout.count > 0 } }
}

internal enum SearchActiveKey: EnvironmentKey {
    static var defaultValue: Bool { false }
}

internal enum SearchSessionKey: EnvironmentKey {
    static var defaultValue: SearchSession? { nil }
}

internal enum SearchPresentationRevisionKey: EnvironmentKey {
    static var defaultValue: Int { 0 }
}

@MainActor internal final class SearchSession {
    weak var node: ViewNode?
    private weak var field: NavigationSearchFieldContent?
    private var presentedQuery: String?
    private var hasDismissActionReader = false
    private(set) var presentationRevision = 0
    var binding: Binding<String>
    private(set) var active = false
    // Set while a pushed screen covers the presented search and has taken its focus.
    var isSuspended = false

    init(node: ViewNode, binding: Binding<String>) {
        self.node = node
        self.binding = binding
    }

    // An environment property can be captured by a closure without reading
    // its wrapped value during body evaluation.
    fileprivate func observeDismissAction() { hasDismissActionReader = true }

    fileprivate func present(field: NavigationSearchFieldContent, query: String) {
        if self.field !== field {
            self.field = field
            presentedQuery = hasDismissActionReader ? nil : query
        } else {
            guard presentedQuery != query else { return }
            presentedQuery = query
        }
        // Attachment and query presentation each refresh the dismissal action.
        presentationRevision += 1
        if hasDismissActionReader { node?.invalidate() }
    }

    func setActive(_ value: Bool) {
        guard active != value else { return }
        active = value
        node?.invalidate()
    }

    func dismiss() {
        isSuspended = false
        guard active || !binding.wrappedValue.isEmpty else { return }
        if let field, field.session === self, field.isFirstResponder { _ = field.resignFirstResponder() }
        setActive(false)
        if !binding.wrappedValue.isEmpty { binding.wrappedValue = "" }
    }
}

private struct SearchConfiguration {
    let text: Binding<String>
    let prompt: String
    let session: SearchSession
}

private enum SearchConfigurationKey: EnvironmentKey {
    static var defaultValue: SearchConfiguration? { nil }
}

private enum RefreshHandlerKey: EnvironmentKey {
    static var defaultValue: (@Sendable () async -> Void)? { nil }
}

internal nonisolated struct RefreshableView<Content: View>: View, LayoutView {
    let content: Content
    let action: @Sendable () async -> Void
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var environment = environment
        environment[RefreshHandlerKey.self] = action
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

internal nonisolated struct SearchableView<Content: View>: View, LayoutView {
    let content: Content
    let text: Binding<String>
    let prompt: Text?
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        requireNoTint(environment)
        let session = node.searchSession ?? SearchSession(node: node, binding: text)
        node.searchSession = session
        session.binding = text
        let configuration = SearchConfiguration(text: text, prompt: prompt?.resolvedContent(in: environment) ?? "Search", session: session)
        var environment = environment
        environment[SearchConfigurationKey.self] = configuration
        environment[SearchSessionKey.self] = session
        environment[SearchPresentationRevisionKey.self] = session.presentationRevision
        environment[SearchActiveKey.self] = session.active
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        if engine.navigationScreen?.search == nil { engine.navigationScreen?.search = configuration }
        return child
    }
}

private struct NavigationRegion {
    let frame: CGRect
    let insets: UIEdgeInsets
    let hasLargeTitle: Bool
    let title: String?
    let replacesNonScrollingTitle: Bool
    let isPushed: Bool
}

private struct NavigationScreenGeometry {
    let offer: CGSize
    let contentFrame: CGRect
    let safeRegion: NavigationRegion
}

private struct NavigationScreenIdentity: Hashable {
    let position: Int
    let type: ObjectIdentifier
}

@MainActor private final class NavigationHostingContentView: UIView {}
// The oracle's tree holds private views of the capsule's size around a bar's items.
@MainActor private final class NavigationButtonShapeView: UIView {}
@MainActor private final class NavigationToolbarHostingView: UIView {}

@MainActor private final class NavigationSearchFieldContent: UISearchTextField {
    weak var session: SearchSession?

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !touches.isEmpty { _ = becomeFirstResponder() }
    }

    override func becomeFirstResponder() -> Bool {
        let focused = super.becomeFirstResponder()
        if focused { session?.setActive(true) }
        return focused
    }

    override func resignFirstResponder() -> Bool {
        let resigned = super.resignFirstResponder()
        if resigned, session?.isSuspended != true { session?.setActive(false) }
        return resigned
    }

    override func insertText(_ text: String) {
        super.insertText(text)
        publishEdit()
    }

    override func deleteBackward() {
        super.deleteBackward()
        publishEdit()
    }

    private func publishEdit() {
        guard let session, let text, text != session.binding.wrappedValue else { return }
        session.binding.wrappedValue = text
    }
}
@MainActor private final class NavigationSearchRegion: UIView {
    let capsule = NavigationSearchView(frame: .zero)
    private var closeButton: NavigationSearchCloseButton?
    private var offscreenBar: NavigationSearchOffscreenBar?

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(capsule)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchRegion.init(coder:)") }

    // A push takes the field off screen without ending its presented search.
    func suspend(covered: [SearchSession]) {
        capsule.suspend(covered: covered)
    }

    func resume() {
        capsule.resume()
    }

    func configure(_ search: SearchConfiguration, turnsCompact: Bool) {
        let presented = search.session.active
        let margin = presented ? NavigationSearchView.presentedMargin : NavigationSearchView.edgeMargin
        let closeSpan = presented ? NavigationSearchView.presentedMargin + NavigationSearchView.height : 0
        capsule.frame = CGRect(x: margin, y: NavigationSearchView.topMargin,
                               width: max(0, bounds.width - 2 * margin - closeSpan), height: NavigationSearchView.height)
        capsule.configure(search, turnsCompact: turnsCompact)
        guard presented else {
            closeButton?.superview?.removeFromSuperview()
            closeButton = nil
            offscreenBar?.removeFromSuperview()
            offscreenBar = nil
            return
        }
        // The recorded presented tree keeps a hidden bar with one button below the screen.
        if offscreenBar == nil {
            let bar = NavigationSearchOffscreenBar(frame: .zero)
            insertSubview(bar, at: 0)
            offscreenBar = bar
        }
        offscreenBar?.frame = CGRect(x: 16, y: bounds.height, width: max(0, bounds.width - 32), height: 54)
        offscreenBar?.button.frame = CGRect(x: max(0, bounds.width - 32) - 45, y: 5, width: 45, height: 45)
        if closeButton == nil {
            let circle = NavigationSearchCloseCapsule(frame: .zero)
            circle.layer.cornerRadius = NavigationSearchView.height / 2
            nashiSetLayerMaterialEdge(circle.layer)
            let button = NavigationSearchCloseButton(frame: CGRect(x: 5, y: 5, width: 38, height: 38))
            circle.addSubview(button)
            addSubview(circle)
            closeButton = button
        }
        let dark = traitCollection.userInterfaceStyle == .dark
        closeButton?.superview?.backgroundColor = dark
            ? UIColor(white: 25.0 / 255, alpha: 1) : .white
        closeButton?.draw(dark: dark)
        closeButton?.session = search.session
        closeButton?.superview?.frame = CGRect(x: bounds.width - NavigationSearchView.presentedMargin - NavigationSearchView.height,
                                               y: NavigationSearchView.topMargin,
                                               width: NavigationSearchView.height, height: NavigationSearchView.height)
    }
}

@MainActor private final class NavigationSearchOffscreenBar: UIView {
    let button = UIView(frame: .zero)

    override init(frame: CGRect) {
        super.init(frame: frame)
        isHidden = true
        // The recorded image has its layer position at half its size but its frame elsewhere (memo P5).
        let image = UIImageView(frame: .zero)
        image.layer.anchorPoint = CGPoint(x: -CGFloat(1) / 134, y: -CGFloat(1) / 18)
        image.frame = CGRect(x: CGFloat(34) / 3, y: CGFloat(35) / 3, width: CGFloat(67) / 3, height: 21)
        button.addSubview(image)
        addSubview(button)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchOffscreenBar.init(coder:)") }
}

@MainActor private final class NavigationSearchCloseCapsule: UIView {}

// One end of a collapsed selection: a bar and its knob, both hidden.
@MainActor private final class NavigationSearchSelectionHandle: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        isHidden = true
        let color = UIColor(red: 20 / 255, green: 111 / 255, blue: 225 / 255, alpha: 1)
        let bar = UIView(frame: CGRect(x: 0, y: 0, width: 2, height: 0))
        let knob = UIView(frame: CGRect(x: -7.25, y: -13.5, width: 16.5, height: 16.5))
        knob.layer.cornerRadius = 8.25
        for view in [bar, knob] {
            view.backgroundColor = color
            view.tintColor = color
            addSubview(view)
        }
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchSelectionHandle.init(coder:)") }
}

@MainActor private final class NavigationSearchCloseButton: UIView {
    weak var session: SearchSession?
    private let imageView = UIImageView(frame: CGRect(x: CGFloat(23) / 3, y: CGFloat(26) / 3,
                                                      width: CGFloat(68) / 3, height: CGFloat(64) / 3))

    override init(frame: CGRect) {
        super.init(frame: frame)
        imageView.isUserInteractionEnabled = false
        addSubview(imageView)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchCloseButton.init(coder:)") }

    private var drawnDark: Bool?
    func draw(dark: Bool) {
        guard drawnDark != dark else { return }
        drawnDark = dark
        imageView.image = Self.closeImage(color: dark ? .white : .black)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !touches.isEmpty { session?.dismiss() }
    }

    // The set's cross where the recorded image showed its ink, in a box 14 points square.
    private static func closeImage(color: UIColor) -> UIImage? {
        SystemIcon.image(named: "xmark", weight: .regular, size: CGSize(width: CGFloat(68) / 3, height: CGFloat(64) / 3),
                         fitting: CGRect(x: 4, y: CGFloat(13) / 3, width: 14, height: 14),
                         color: color.cgColor, scale: 3)
    }
}

// What a focused search field adds: the insertion point, the two ends of a collapsed selection
// and an empty anchor below the insertion point (docs/spec/SwiftUI/Searchable.md, "Presented search").
// It is the second, private scroll view of a presented search (SwiftUI/List/searchable_second_scroll_class).
@MainActor private final class NavigationSearchEditingView: UIScrollView {
    private let caret = UIView(frame: .zero)
    private let handles = [NavigationSearchSelectionHandle(frame: .zero), NavigationSearchSelectionHandle(frame: .zero)]
    private let anchor = UIView(frame: .zero)

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        clipsToBounds = false
        contentInsetAdjustmentBehavior = .never
        caret.backgroundColor = UIColor(red: 0, green: 136 / 255, blue: 1, alpha: 1)
        addSubview(caret)
        for handle in handles { addSubview(handle) }
        let hidden = UIView(frame: .zero)
        hidden.isHidden = true
        anchor.addSubview(hidden)
        addSubview(anchor)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchEditingView.init(coder:)") }

    func place(textStart: CGFloat, textWidth: CGFloat) {
        let end = textStart + textWidth
        caret.frame = CGRect(x: end, y: 8, width: 2, height: 22)
        for handle in handles { handle.frame = CGRect(x: textStart, y: 0, width: 0, height: 0) }
        anchor.frame = CGRect(x: end + 1, y: 33, width: 0, height: 0)
    }
}

@MainActor private final class NavigationSearchClearAccessory: UIView {
    let imageView = UIImageView(frame: .zero)

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(imageView)
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchClearAccessory.init(coder:)") }
}

@MainActor private final class NavigationSearchView: UIView {
    static let height: CGFloat = 48
    static let edgeMargin: CGFloat = 28
    static let topMargin: CGFloat = 10
    static let additionalInset: CGFloat = 52
    static let presentedMargin: CGFloat = 12
    // The capsule and the gap between it and the keyboard under a presented search.
    static let presentedSpan: CGFloat = height + presentedMargin
    private static let textStart: CGFloat = 124 / 3

    private let field = NavigationSearchFieldContent(frame: .zero)
    private let icon = UIImageView(frame: .zero)
    private let label = nashiMakeSearchLabel(.zero)
    private var fill: CALayer?
    private var paintedTint: UIColor?
    private var clearAccessory: NavigationSearchClearAccessory?
    private var previousQuery: String?
    private var usesCompactMagnifier = false
    private var editing: NavigationSearchEditingView?

    override init(frame: CGRect) {
        super.init(frame: frame)
        nashiSetFieldContentHosted(field)
        addSubview(field)
        field.addSubview(icon)
        field.addSubview(label)
        icon.isUserInteractionEnabled = false
        label.isUserInteractionEnabled = false
        icon.tintColor = .black
        label.font = .systemFont(ofSize: 17)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchView.init(coder:)") }

    func suspend(covered: [SearchSession]) {
        guard let session = field.session, field.isFirstResponder,
              covered.contains(where: { $0 === session }) else { return }
        session.isSuspended = true
        _ = field.resignFirstResponder()
    }

    func resume() {
        guard window != nil, let session = field.session, session.isSuspended else { return }
        session.isSuspended = false
        // The returning field holds its clear button below its other contents, as a new field does.
        if let clearAccessory { field.insertSubview(clearAccessory, at: 0) }
        if !field.becomeFirstResponder() { session.setActive(false) }
    }

    func configure(_ search: SearchConfiguration, turnsCompact: Bool) {
        let value = search.text.wrappedValue
        if field.session !== search.session {
            clearAccessory?.removeFromSuperview()
            clearAccessory = nil
            previousQuery = nil
            usesCompactMagnifier = false
        } else if turnsCompact {
            useCompactMagnifier()
        }
        field.session = search.session
        search.session.present(field: field, query: value)
        if field.text != value { field.text = value }
        field.placeholder = search.prompt.isEmpty ? nil : search.prompt
        label.text = value.isEmpty ? search.prompt : value
        nashiSetSearchLabelShowsQuery(label, !value.isEmpty)
        fill?.removeFromSuperlayer()
        let dark = traitCollection.userInterfaceStyle == .dark
        let shape = nashiMakeBarShapeLayer(bounds, dark: dark)
        layer.insertSublayer(shape, at: 0)
        fill = shape
        field.frame = bounds.insetBy(dx: 5, dy: 5)
        // The compact accessories also follow the first change of the query and a presented search.
        if search.session.active || previousQuery.map({ $0 != value }) == true { usesCompactMagnifier = true }
        layoutMagnifier()
        if !value.isEmpty, clearAccessory == nil {
            let accessory = NavigationSearchClearAccessory(frame: .zero)
            let size = previousQuery == nil ? CGSize(width: 20, height: 20) : CGSize(width: CGFloat(59) / 3, height: 19)
            accessory.imageView.image = Self.clearImage(size: size)
            accessory.frame.size = size
            accessory.imageView.frame = CGRect(origin: .zero, size: size)
            if previousQuery == nil { field.insertSubview(accessory, at: 0) }
            else { field.addSubview(accessory) }
            clearAccessory = accessory
        }
        if let accessory = clearAccessory {
            let size = accessory.bounds.size
            accessory.frame.origin = CGPoint(x: max(0, field.bounds.width - CGFloat(103) / 3),
                                             y: size.height == 20 ? CGFloat(26) / 3 : CGFloat(29) / 3)
        }
        previousQuery = value
        let scale = UIScreen.main.scale
        let measured = ((label.text ?? "") as NSString).size(withAttributes: [.font: label.font!])
        let trailing = clearAccessory?.frame.minX ?? field.bounds.width
        let width = min(max(0, trailing - 42), ceil(measured.width * scale) / scale)
        label.frame = CGRect(x: 42, y: 9, width: width, height: 61 / 3)
        configureEditing(presented: search.session.active, value: value)
    }

    private func configureEditing(presented: Bool, value: String) {
        guard presented else {
            editing?.removeFromSuperview()
            editing = nil
            return
        }
        let view = editing ?? NavigationSearchEditingView(frame: .zero)
        editing = view
        if view.superview !== field, let index = field.subviews.firstIndex(of: label) {
            field.insertSubview(view, at: index + 1)
        }
        view.frame = field.bounds
        let scale = UIScreen.main.scale
        let measured = (value as NSString).size(withAttributes: [.font: label.font!]).width
        view.place(textStart: Self.textStart, textWidth: (measured * scale).rounded() / scale)
    }

    func useCompactMagnifier() {
        usesCompactMagnifier = true
        layoutMagnifier()
    }

    private func layoutMagnifier() {
        // The field's own black would not show on the dark fill; any other tint is painted as it is.
        let tint: UIColor = traitCollection.userInterfaceStyle == .dark && icon.tintColor == .black ? .white : icon.tintColor
        if paintedTint != tint {
            paintedTint = tint
            icon.image = Self.magnifierImage(tint: tint)
        }
        icon.frame = usesCompactMagnifier
            ? CGRect(x: 13, y: CGFloat(28) / 3, width: CGFloat(61) / 3, height: CGFloat(56) / 3)
            : CGRect(x: 13, y: 9, width: CGFloat(62) / 3, height: CGFloat(58) / 3)
    }

    // The set's filled circle with a cross cut out of it, as large as the image view allows.
    private static func clearImage(size: CGSize) -> UIImage? {
        SystemIcon.image(named: "xmark.circle.fill", weight: .regular, size: size,
                         fitting: CGRect(origin: .zero, size: size),
                         color: UIColor(white: 0.55, alpha: 1).cgColor, scale: 3)
    }

    // The set's magnifying glass, thin, as large as the image view's larger recorded box allows.
    private static func magnifierImage(tint: UIColor) -> UIImage? {
        let size = CGSize(width: CGFloat(62) / 3, height: CGFloat(58) / 3)
        return SystemIcon.image(named: "magnifyingglass", weight: .light, size: size,
                                fitting: CGRect(origin: .zero, size: size), color: tint.cgColor, scale: 3)
    }
}

// Internal Swift ABI entry points defined in UIKit/UIView.swift.
@_silgen_name("_NashiKeyboardFrame")
@MainActor
private func nashiKeyboardFrame() -> CGRect

@_silgen_name("_NashiKeyboardIsUp")
@MainActor
private func nashiKeyboardIsUp() -> Bool

// Internal Swift ABI entry points defined in UIKit's navigation implementation.
@_silgen_name("_NashiMakeBarShapeLayer")
@MainActor
private func nashiMakeBarShapeLayer(_ frame: CGRect, dark: Bool) -> CALayer

@_silgen_name("_NashiSetLayerMaterialEdge")
private func nashiSetLayerMaterialEdge(_ layer: CALayer)

@_silgen_name("_NashiMakeNavigationLabel")
@MainActor
private func nashiMakeNavigationLabel(_ frame: CGRect) -> UILabel

@_silgen_name("_NashiMakeSearchLabel")
@MainActor
private func nashiMakeSearchLabel(_ frame: CGRect) -> UILabel

@_silgen_name("_NashiSetFieldContentHosted")
@MainActor
private func nashiSetFieldContentHosted(_ field: UITextField)

@_silgen_name("_NashiSetSearchLabelShowsQuery")
@MainActor
private func nashiSetSearchLabelShowsQuery(_ label: UILabel, _ showsQuery: Bool)

@_silgen_name("_NashiMakeRefreshStatusLabel")
@MainActor
private func nashiMakeRefreshStatusLabel(_ frame: CGRect) -> UILabel

@_silgen_name("_NashiMakeHostedNavigationController")
@MainActor
private func nashiMakeHostedNavigationController(_ bar: UINavigationBar) -> UINavigationController

@MainActor private final class NavigationHostingController: UIViewController {
    override func loadView() { view = NavigationHostingContentView(frame: .zero) }
}

@MainActor private final class RefreshIndicatorContent: UIView {}

@MainActor private final class HostedRefreshControl: UIRefreshControl {}

@MainActor private final class RefreshIndicatorPresentation {
    let view = UIView(frame: .zero)
    let control = HostedRefreshControl(frame: .zero)
    private let inactiveContent = RefreshIndicatorContent(frame: .zero)
    private let activity = UIView(frame: .zero)
    private let status = nashiMakeRefreshStatusLabel(.zero)

    init() {
        view.addSubview(control)
        control.addSubview(inactiveContent)
        control.isHidden = true
        inactiveContent.addSubview(activity)
        inactiveContent.addSubview(status)
        status.backgroundColor = .clear
        status.font = .systemFont(ofSize: 12)
        status.text = nil
    }

    func layout(width: CGFloat, y: CGFloat) {
        view.frame = CGRect(x: 0, y: y, width: width, height: 60)
        control.frame = view.bounds
        inactiveContent.frame = control.bounds
        activity.frame = CGRect(x: (width - 100) / 2, y: -20, width: 100, height: 100)
        status.frame = CGRect(x: 10, y: CGFloat(146) / 3, width: max(0, width - 20), height: 0)
    }
}

@MainActor private final class NavigationHostingBar: UINavigationBar {
    var presentsScrollingTitle = false
    var retainsEmptyTitle = false
    private var emptyTitle: UILabel?
    private weak var hostedRefreshControl: UIView?
    private var scrolledContent: (collapsed: Bool, ground: UIColor)?
    private let fade = NavigationBarFade(frame: .zero)

    // The look over scrolled content is the target's own (NavigationStack memo, "The bar over scrolled content").
    func showScrolledContent(_ content: (collapsed: Bool, ground: UIColor)?) {
        guard scrolledContent != nil || content != nil else { return }
        scrolledContent = content
        setNeedsLayout()
    }

    func installRefreshControl(_ control: UIView?) {
        if hostedRefreshControl !== control { hostedRefreshControl?.removeFromSuperview() }
        hostedRefreshControl = control
        if let control { insertSubview(control, at: 0) }
    }

    override func layoutSubviews() {
        emptyTitle?.removeFromSuperview()
        emptyTitle = nil
        super.layoutSubviews()
        fade.removeFromSuperview()
        if let scrolledContent {
            let above = window.map { max(0, convert(bounds, to: $0).minY) } ?? 0
            // Under an expanded title only the large title is this high, and it stays clear.
            fade.show(scrolledContent.ground, above: above, reach: scrolledContent.collapsed ? 64 : 0, width: bounds.width)
            insertSubview(fade, at: 0)
        }
        let collapsed = scrolledContent?.collapsed ?? false
        func updateLabels(_ view: UIView) {
            for subview in view.subviews {
                if let label = subview as? UILabel {
                    if presentsScrollingTitle && label.font.pointSize == 34 {
                        label.removeFromSuperview()
                    } else if label.font.pointSize == 34, let window {
                        // Respect the screen margin when the enclosing stack is already inset (G9).
                        let inset = max(0, convert(bounds, to: window).minX - window.bounds.minX)
                        label.frame.origin.x -= min(label.frame.minX, inset)
                    } else if label.font.pointSize == 17 && collapsed, let container = label.superview,
                              container.alpha == 0 {
                        // The inline title of a collapsed bar stands where an inline bar has it.
                        container.alpha = 1
                        container.frame.origin.y -= 15
                    }
                } else { updateLabels(subview) }
            }
        }
        updateLabels(self)
        if retainsEmptyTitle {
            let label = nashiMakeNavigationLabel(.zero)
            label.font = .systemFont(ofSize: 17)
            label.isHidden = true
            addSubview(label)
            emptyTitle = label
        }
    }
}

// The ground's color over what scrolls under the bar, thinning downward to nothing.
@MainActor private final class NavigationBarFade: UIView {
    private var ground = UIColor.clear
    private var above: CGFloat = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.isOpaque = false
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationBarFade.init(coder:)") }

    /// `above` is the height of the screen over the bar, which the fade covers too.
    /// `reach` is how far below the bar's top the fade goes.
    func show(_ ground: UIColor, above: CGFloat, reach: CGFloat, width: CGFloat) {
        let frame = CGRect(x: 0, y: -above, width: width, height: above + reach)
        guard ground != self.ground || above != self.above || frame != self.frame else { return }
        self.ground = ground
        self.above = above
        self.frame = frame
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        let collapsed = bounds.height > above
        let alphas: [CGFloat] = collapsed ? [1, 0.92, 0] : [1, 0]
        let colors = alphas.map { ground.withAlphaComponent($0).cgColor }
        let locations: [CGFloat] = collapsed ? [0, (above + 40) / bounds.height, 1] : [0, 1]
        guard let context = UIGraphicsGetCurrentContext(),
              let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: locations)
        else { nashiUnimplemented("NavigationBarFade.draw(_:)") }
        context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: bounds.height), options: [])
    }
}

@MainActor private final class NavigationMount {
    var scrolledContent: (collapsed: Bool, ground: UIColor)?
    var path = NavigationPath()
    var elementType: ObjectIdentifier?
    var pushed: [AnyView] = []
    var binding: Binding<NavigationPath>?
    var registrations: [ObjectIdentifier: NavigationRegistration] = [:]
    var destinations: [NavigationScreenIdentity: (element: NavigationElement, owner: ObjectIdentifier?, revision: Int, view: any View)] = [:]
    weak var node: ViewNode?
    let bar = NavigationHostingBar(frame: .zero)
    lazy var controller = nashiMakeHostedNavigationController(bar)
    var automaticContainer: UIView?
    var controllers: [AnyHashable: UIViewController] = [:]
    var preferences: [AnyHashable: Preferences] = [:]
    var didInstall = false
    var initialRevision: Int?
    var visibleScreen: AnyHashable?
    // Counts the changes of the visible screen: what was seen before one says nothing after it.
    var presentation = 0
    var presentsRootScreen: Bool { visibleScreen == AnyHashable(0) }
    var fieldAwaitingItem: Int?
    var fieldBesideItem: Int?
    var screensWithItem: Set<AnyHashable> = []
    var screenRevisions: [AnyHashable: Int] = [:]
    var screenGeometry: [AnyHashable: NavigationScreenGeometry] = [:]
    var presentedScreens: Set<AnyHashable> = []
    var toolbarViews: [ObjectIdentifier: NavigationToolbarHostingView] = [:]
    private var buttonShape: NavigationButtonShapeView?

    // The one shape behind the bar's buttons, under their views (NavigationStack memo, "The shape behind a text button").
    func showsItemShape(_ frame: CGRect?, dark: Bool) {
        buttonShape?.removeFromSuperview()
        buttonShape = nil
        guard let frame, let lowest = bar.subviews.first(where: { $0 is NavigationToolbarHostingView }) else { return }
        let shape = NavigationButtonShapeView(frame: frame)
        shape.isUserInteractionEnabled = false
        shape.layer.addSublayer(nashiMakeBarShapeLayer(shape.bounds, dark: dark))
        bar.insertSubview(shape, belowSubview: lowest)
        buttonShape = shape
    }
    var previousToolbars: [AnyHashable: [NavigationToolbarInput]] = [:]
    var lastRenderedPath = NavigationPath()
    let searchView = NavigationSearchRegion(frame: .zero)
    var presentedPathCount = 0
    // A screen reads the app's accessibility writes until the turn after it is installed.
    private var installedScreens: Set<AnyHashable> = []
    private var newScreens: Set<AnyHashable> = []

    func holdsAccessibilityWrites(of key: AnyHashable, environment: EnvironmentValues, engine: ViewEngine) -> Bool {
        if installedScreens.insert(key).inserted && environment.servesAccessibilityClient {
            newScreens.insert(key)
            RunLoop.main.perform { [weak self, weak engine] in
                MainActor.assumeIsolated {
                    self?.newScreens.removeAll()
                    engine?.invalidate()
                }
            }
        }
        return newScreens.contains(key)
    }
    func forgetScreens(except keys: [AnyHashable]) { installedScreens.formIntersection(keys) }

    func activate(_ target: NavigationTarget) {
        switch target {
        case .value(let element):
            guard registrations[element.type] != nil, elementType == nil || elementType == element.type else { return }
            var next = path
            next.elements.append(element)
            pushed.removeAll()
            path = next
            presentedPathCount = next.count
            binding?.wrappedValue = next
        case .destination(let destination): pushed.append(destination)
        }
        node?.invalidate()
    }
    func back() {
        if !pushed.isEmpty { pushed.removeLast() }
        else if !path.isEmpty {
            path.removeLast(min(path.count, max(1, path.count - presentedPathCount + 1)))
            presentedPathCount = path.count
            binding?.wrappedValue = path
        }
        node?.invalidate()
    }
}

internal nonisolated struct NavigationTitleView<Content: View>: View, LayoutView {
    let content: Content
    let title: Text
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let title = title.resolvedContent(in: environment)
        let contentNode = node.child(0)
        if let screen = engine.navigationScreen, !screen.legacy, let previous = node.updateValue as? String, previous != title {
            contentNode.refreshNavigationContent()
        }
        node.updateValue = title
        let child = engine.build(content, node: contentNode, environment: environment, revision: revision)
        if engine.navigationScreen?.defersRootBar == false, engine.navigationScreen?.title == nil { engine.navigationScreen?.title = title }
        return child
    }
}

internal nonisolated struct NavigationDestinationView<Content: View, Data: Hashable, Destination: View>: View, LayoutView {
    let content: Content
    let destination: (Data) -> Destination
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        let key = ObjectIdentifier(Data.self)
        if !engine.isBuildingList, engine.navigationScreen?.registrations[key] == nil {
            if node.inputRevision != revision || node.updateValue == nil {
                if let previous = node.updateValue as? (Data) -> Destination, equal(previous, destination) {
                    // Keep the registration identity when its closure has not changed.
                } else { node.bodyRevision = engine.nextRevision() }
                node.updateValue = destination
                node.inputRevision = revision
            }
            engine.navigationScreen?.registrations[key] = NavigationRegistration(owner: ObjectIdentifier(node), revision: node.bodyRevision, make: { element in
                destination(element.value as! Data)
            })
        }
        return child
    }
}

@MainActor private protocol NavigationToolbarItem {
    var itemView: any View { get }
}
extension ToolbarItem: NavigationToolbarItem {
    fileprivate var itemView: any View { content }
}

private func isEmptyToolbarContent<V: View>(_ view: V) -> Bool {
    V.self == EmptyView.self || V.Body.self == EmptyView.self
}

internal nonisolated struct NavigationToolbarView<Content: View, Items: ToolbarContent>: View, LayoutView {
    let content: Content
    let toolbar: Items
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let contentNode = node.child(0)
        node.retiresToolbarLast = engine.navigationScreen != nil
        let item = toolbar as? any NavigationToolbarItem
        if let screen = engine.navigationScreen, !screen.legacy, let previous = node.updateValue as? any View, let item, !equal(previous, item.itemView) {
            contentNode.refreshNavigationContent()
        }
        node.updateValue = item?.itemView
        let removalStart = engine.removalPosition
        let child = engine.build(content, node: contentNode, environment: environment, revision: revision)
        guard let item, engine.navigationScreen?.defersRootBar != true,
              !isEmptyToolbarContent(item.itemView) else { return child }
        let contentRemovals = engine.navigationScreen?.isVisible == false ? engine.takeRemovals(from: removalStart) : []
        let itemNode = node.child(1)
        let itemLayout = engine.build(item.itemView, node: itemNode, environment: environment, revision: revision)
        engine.appendRemovals(contentRemovals)
        if let screen = engine.navigationScreen {
            // A dark bar's button text is a little short of white (SwiftUI/SystemFont/dark_navigation_bar_points).
            var barEnvironment = environment
            var barLayout = itemLayout
            if environment.colorScheme == .dark && environment.foregroundPaint == nil {
                barEnvironment.foregroundPaint = .fixed(UIColor(white: 243.0 / 255, alpha: 1))
                barLayout = engine.build(item.itemView, node: itemNode, environment: barEnvironment, revision: revision)
            }
            let input = NavigationToolbarInput(view: item.itemView, node: itemNode, environment: barEnvironment, revision: revision)
            screen.toolbar.append(NavigationToolbarLayout(layout: barLayout, input: input))
            return child
        }
        // An unattached toolbar still measures its content and contributes preferences (U7).
        var result = child
        result.draw = { rect, _ in
            var preferences = child.render(in: rect)
            let size = itemLayout.size(.zero)
            let frame = placed(size, in: .zero, alignment: .center, environment: environment)
            merge(&preferences, HiddenLayout.$active.withValue(true) { itemLayout.render(in: frame) })
            return preferences
        }
        result.finish = { $0 }
        return result
    }
}

internal nonisolated struct NavigationLinkView<Label: View>: View, LayoutView {
    let label: Label
    let target: NavigationTarget?
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        requireNoTint(environment)
        let mount = engine.navigationMount
        engine.navigationScreen?.hasLink = true
        var labelEnvironment = environment
        labelEnvironment.isEnabled = environment.isEnabled && mount != nil && target != nil
        let action = TapAction.button { if let target { mount?.activate(target) } }
        let child = TapLayoutView(content: label, count: 1, action: action, isButton: true)
            .layout(engine: engine, node: node, environment: labelEnvironment, revision: revision)
        guard engine.isBuildingList else { return child }
        let disclosureWidth: CGFloat = 22
        var result = child
        // A linked row fills the width it is offered, so that its mark stands at the row's edge.
        result.sizing = { offer in
            let unspecified = offer.width.isNaN || offer.width == .greatestFiniteMagnitude
            let size = child.size(CGSize(width: offer.width.isNaN ? .nan : max(0, offer.width - disclosureWidth), height: offer.height))
            let width = size.width + disclosureWidth
            return CGSize(width: unspecified ? width : max(width, offer.width), height: size.height)
        }
        result.draw = { rect, _ in
            let width = max(0, rect.width - disclosureWidth)
            let x = environment.layoutDirection == .rightToLeft ? rect.maxX - width : rect.minX
            let frame = CGRect(x: x, y: rect.minY, width: width, height: rect.height)
            if labelEnvironment.isEnabled && !HiddenLayout.active {
                engine.tapRegions.append(.init(node: ObjectIdentifier(node), rect: rect, count: 1, action: action))
            }
            let size = child.size(frame.size)
            let preferences = child.render(in: placed(size, in: frame, alignment: .leading, environment: environment))
            engine.drawDisclosureMark(in: rect, enabled: labelEnvironment.isEnabled, environment: environment)
            return preferences
        }
        result.finish = { $0 }
        return result
    }
}

internal nonisolated struct NavigationStackView<Root: View>: View, LayoutView {
    let root: Root
    let path: Binding<NavigationPath>?
    let elementType: ObjectIdentifier?
    var legacy = false
    var automaticStyle = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        requireNoTint(environment)
        let mount = (node.updateValue as? NavigationMount) ?? NavigationMount()
        node.updateValue = mount
        mount.node = node
        if mount.initialRevision == nil { mount.initialRevision = revision }
        mount.binding = path
        mount.elementType = elementType
        let navigation = mount.controller
        node.removal = {
            navigation.willMove(toParent: nil)
            navigation.viewIfLoaded?.removeFromSuperview()
            navigation.removeFromParent()
            mount.automaticContainer?.removeFromSuperview()
        }
        if let path {
            let newPath = EvaluationContext.mountedBindingRead.withValue(true) {
                EvaluationContext.evaluate(on: node) { path.wrappedValue }
            }
            if newPath != mount.path {
                mount.path = newPath
                mount.pushed.removeAll()
            }
        }
        let previousMount = engine.navigationMount
        let previousScreen = engine.navigationScreen
        engine.navigationMount = mount
        defer {
            engine.navigationMount = previousMount
            engine.navigationScreen = previousScreen
        }
        var screens: [NavigationScreen] = []
        var screenKeys: [AnyHashable] = []
        var screenLayouts: [ViewLayout] = []
        var screenViews: [any View] = []
        var resolvingScreen: ViewNode?
        func build(_ view: any View, key: AnyHashable) -> ViewLayout {
            let screen = NavigationScreen()
            screen.legacy = legacy
            screen.isPushed = !screens.isEmpty
            screen.defersRootBar = automaticStyle && screens.isEmpty && mount.initialRevision == revision
            screen.search = environment[SearchConfigurationKey.self]
            screens.append(screen)
            screenKeys.append(key)
            screen.isVisible = screens.count == 1 + mount.path.count + mount.pushed.count || (!mount.didInstall && screens.count == 1)
            engine.navigationScreen = screen
            let childNode = node.child(key)
            var screenEnvironment = environment
            // A presentation reads the write again in the root screen only.
            if mount.holdsAccessibilityWrites(of: key, environment: environment, engine: engine) {
                screenEnvironment.holdsAccessibilityWrites = true
            } else if screen.isPushed {
                screenEnvironment.holdsAccessibilityWrites = false
            }
            let layout = engine.build(view, node: childNode, environment: screenEnvironment, revision: revision)
            let bodyRevision = childNode.navigationBodyRevision
            if let previous = mount.screenRevisions[key], previous != bodyRevision { mount.preferences.removeValue(forKey: key) }
            mount.screenRevisions[key] = bodyRevision
            screenLayouts.append(layout)
            screenViews.append(view)
            return layout
        }
        let pathChanged = mount.lastRenderedPath != mount.path
        mount.lastRenderedPath = mount.path
        var visible = build(root, key: 0)
        mount.registrations = screens[0].registrations
        var currentDestinations: [NavigationScreenIdentity: (element: NavigationElement, owner: ObjectIdentifier?, revision: Int, view: any View)] = [:]
        for (index, element) in mount.path.elements.enumerated() {
            let key = NavigationScreenIdentity(position: index, type: element.type)
            let registration = mount.registrations[element.type]
            if engine.isRendering, registration != nil, let previous = mount.destinations[key],
               previous.owner == nil, previous.element == element {
                // Resolve a waiting element by removing its placeholder before pushing
                // the registered destination. The preceding screen appears in between (T5).
                let index = screens.count - 1
                let preceding = screens[index]
                preceding.isVisible = true
                preceding.title = nil
                preceding.search = environment[SearchConfigurationKey.self]
                preceding.refreshesList = false
                preceding.toolbar.removeAll()
                preceding.registrations.removeAll()
                preceding.hasLink = false
                engine.navigationScreen = preceding
                let precedingNode = node.child(screenKeys[index])
                visible = engine.build(screenViews[index], node: precedingNode, environment: environment, revision: revision)
                screenLayouts[index] = visible
                resolvingScreen = precedingNode
                break
            }
            let destination: (element: NavigationElement, owner: ObjectIdentifier?, revision: Int, view: any View)
            if let previous = mount.destinations[key], let registration, previous.element == element,
               previous.owner == registration.owner, previous.revision == registration.revision || pathChanged {
                destination = (element, registration.owner, registration.revision, previous.view)
            } else if let registration {
                destination = (element, registration.owner, registration.revision, registration.make(element))
            } else {
                destination = (element, nil, -1, EmptyView())
            }
            currentDestinations[key] = destination
            visible = build(destination.view, key: key)
            mount.registrations.merge(screens.last!.registrations) { first, _ in first }
            // A path may retain values beyond an unresolved screen. These do not
            // get controllers until the missing registration becomes available (T2).
            if registration == nil { break }
        }
        mount.forgetScreens(except: screenKeys)
        mount.destinations = currentDestinations
        mount.presentedPathCount = currentDestinations.count
        if resolvingScreen == nil {
            for (index, destination) in mount.pushed.enumerated() {
                visible = build(destination, key: "destination-\(index)")
                mount.registrations.merge(screens.last!.registrations) { first, _ in first }
            }
        }
        let screen = screens.last!
        let hasBack = screens.count > 1
        let hasTitle = !(screen.title ?? "").isEmpty
        let largeTitle = screen.defersRootBar || (hasTitle && !(screens[0].title ?? "").isEmpty)
        // A presented search hides the bar and lifts the field above the keyboard.
        let presentsSearch = screen.search?.session.active == true
        let barHeight: CGFloat = presentsSearch ? 0 : largeTitle ? 106 : (hasTitle || hasBack || !screen.toolbar.isEmpty || screen.search != nil ? 54 : 0)
        let refreshRoot = !mount.didInstall && path != nil && (!screens[0].registrations.isEmpty || screens[0].hasLink || !mount.path.isEmpty)
        let layout = visible
        return ViewLayout(count: 1, sizing: { offer in
            CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height))
        }, draw: { rect, _ in
            let safe = engine.detachedSheetInsets ?? engine.host?.safeAreaInsets ?? .zero
            let hostFrame = engine.host.map { $0.convert($0.bounds, to: $0.window) } ?? rect
            let safeTop = hostFrame.minY + safe.top
            let safeBottom = hostFrame.maxY - safe.bottom
            let keyboard = engine.keyboardOverlap(hostFrame)
            let frameTop = rect.minY <= safeTop ? min(rect.minY, hostFrame.minY) : rect.minY
            // Content that ends at the keyboard or below the container's safe area reaches the screen's edge.
            let frameBottom = rect.maxY >= min(safeBottom, hostFrame.maxY - keyboard) ? max(rect.maxY, hostFrame.maxY) : rect.maxY
            let contentTop = max(rect.minY, safeTop)
            let contentBottom = max(contentTop, min(rect.maxY, safeBottom))
            let top = contentTop - frameTop
            let bottom = frameBottom - contentBottom
            let frame = CGRect(x: rect.minX, y: frameTop, width: rect.width, height: frameBottom - frameTop)
            let contentHeight = contentBottom - contentTop
            let clearance = barHeight > 0 ? min(contentHeight, max(0, (engine.inheritedEnvironment == nil ? 10 : 16) - top)) : 0
            let barFrame = CGRect(x: rect.minX, y: contentTop + clearance, width: rect.width, height: min(contentHeight - clearance, barHeight))
            var searchInset = screen.search == nil ? 0 : NavigationSearchView.additionalInset
            if presentsSearch, let window = engine.host?.window {
                let fieldTop = window.bounds.maxY - nashiKeyboardFrame().height - NavigationSearchView.presentedSpan
                searchInset = max(searchInset, contentBottom - (fieldTop - NavigationSearchView.topMargin))
            }
            let region = CGRect(x: rect.minX, y: barFrame.maxY, width: rect.width, height: max(0, contentBottom - barFrame.maxY - searchInset))
            let oldDrawingView = engine.drawingView
            let oldRegion = engine.navigationRegion
            let oldMount = engine.navigationMount
            let oldScreen = engine.navigationScreen
            engine.navigationMount = mount
            defer { engine.navigationMount = oldMount; engine.navigationScreen = oldScreen }
            let scrollingTitle = largeTitle && !presentsSearch && layout.isScrollingList ? screen.title : nil
            let priorRegion = mount.screenGeometry[screenKeys.last!]?.safeRegion
            let replacesNonScrollingTitle = scrollingTitle != nil && priorRegion?.hasLargeTitle == true && priorRegion?.title == nil
            let visibleRegion = NavigationRegion(frame: frame, insets: UIEdgeInsets(top: top + clearance + barFrame.height, left: 0, bottom: bottom + searchInset, right: 0), hasLargeTitle: largeTitle && !presentsSearch, title: scrollingTitle, replacesNonScrollingTitle: replacesNonScrollingTitle, isPushed: hasBack)
            engine.navigationRegion = visibleRegion
            if let host = engine.host, let owner = engine.controller, !HiddenLayout.active {
                let staysOnScreen = mount.visibleScreen == screenKeys.last
                if !staysOnScreen {
                    mount.visibleScreen = screenKeys.last
                    mount.presentation += 1
                }
                let itemCount = screen.toolbar.count { $0.layout.count > 0 }
                let firstButtonArrives = itemCount == 1 && mount.fieldAwaitingItem == mount.presentation
                    && !mount.screensWithItem.contains(screenKeys.last!)
                if itemCount > 0 { mount.screensWithItem.insert(screenKeys.last!) }
                mount.screensWithItem.formIntersection(screenKeys)
                let navigation = mount.controller
                let attaching = navigation.parent !== owner
                if attaching { owner.addChild(navigation) }
                // Automatic NavigationView has an enclosing public UIView in its
                // mounted hierarchy (titled_default and title_change_default).
                if automaticStyle {
                    let container = mount.automaticContainer ?? UIView(frame: .zero)
                    mount.automaticContainer = container
                    if container.superview !== host { host.addSubview(container) }
                    container.frame = host.convert(frame, from: host.window)
                    container.backgroundColor = host.backgroundColor
                    if navigation.view.superview !== container { container.addSubview(navigation.view) }
                } else {
                    mount.automaticContainer?.removeFromSuperview()
                    if navigation.view.superview !== host { host.addSubview(navigation.view) }
                }
                if attaching { navigation.didMove(toParent: owner) }
                let controllers = zip(screenKeys, screens).map { key, screen -> UIViewController in
                    let controller = mount.controllers[key] ?? NavigationHostingController(nibName: nil, bundle: nil)
                    mount.controllers[key] = controller
                    if controller.navigationItem.title != screen.title { controller.navigationItem.title = screen.title }
                    controller.navigationItem.largeTitleDisplayMode = largeTitle && (screen.defersRootBar || screen.title?.isEmpty == false) ? .always : .never
                    return controller
                }
                mount.controllers = mount.controllers.filter { screenKeys.contains($0.key) }
                if navigation.viewControllers != controllers { navigation.setViewControllers(controllers, animated: false) }
                navigation.view.frame = navigation.view.superview?.convert(frame, from: host.window) ?? frame
                navigation.view.isUserInteractionEnabled = false
                let bar = navigation.navigationBar
                if bar.prefersLargeTitles != largeTitle { bar.prefersLargeTitles = largeTitle }
                mount.bar.presentsScrollingTitle = largeTitle && layout.isScrollingList
                if !screen.refreshesList { mount.bar.installRefreshControl(nil) }
                let coveredDestination = screens.count > 2 && screens.dropLast().last?.title?.isEmpty == false
                mount.bar.retainsEmptyTitle = hasBack && (mount.bar.retainsEmptyTitle || (!hasTitle && coveredDestination && layout.count > 0))
                bar.setNeedsLayout()
                if barHeight > 0 {
                    if bar.superview == nil { navigation.view.addSubview(bar) }
                    bar.frame = navigation.view.convert(barFrame, from: host.window)
                } else { bar.removeFromSuperview() }
                engine.drawingView = navigation.topViewController?.view
                let coveredSearches = screens.dropLast().compactMap { $0.search?.session }
                    .filter { $0 !== screen.search?.session }
                mount.searchView.suspend(covered: coveredSearches)
                if let search = screen.search, !screen.defersSearchRowPresentation {
                    let searchFrame = CGRect(x: frame.minX, y: region.maxY, width: frame.width,
                                             height: max(0, frame.maxY - region.maxY))
                    let searchView = mount.searchView
                    if searchView.superview !== navigation.view { navigation.view.addSubview(searchView) }
                    searchView.frame = navigation.view.convert(searchFrame, from: host.window)
                    // A presented field turns compact when a list replaces the content above it,
                    // its first button appears, or its screen changes beside a button, on a large-title root.
                    let changesBesideItem = engine.passFollowsChange && itemCount > 0
                        && mount.fieldBesideItem == mount.presentation
                    let turnsCompact = mount.presentsRootScreen && largeTitle
                        && ((replacesNonScrollingTitle && staysOnScreen) || firstButtonArrives || changesBesideItem)
                    searchView.configure(search, turnsCompact: turnsCompact)
                    if search.session.isSuspended { engine.enqueueDelivery { searchView.resume() } }
                    mount.fieldAwaitingItem = itemCount == 0 ? mount.presentation : nil
                    mount.fieldBesideItem = itemCount > 0 ? mount.presentation : nil
                    engine.searchInputRegions.append(searchView)
                } else {
                    mount.searchView.removeFromSuperview()
                    mount.fieldAwaitingItem = nil
                    mount.fieldBesideItem = nil
                }
            }
            for index in screenKeys.dropLast().indices where mount.preferences[screenKeys[index]] == nil {
                engine.navigationScreen = screens[index]
                let covered = screenLayouts[index]
                let key = screenKeys[index]
                let coveredFrame: CGRect
                if let previous = mount.screenGeometry[key], covered.size(previous.offer) == previous.contentFrame.size {
                    // Covered content with unchanged dimensions keeps its last presented region (N11).
                    coveredFrame = previous.contentFrame
                    engine.navigationRegion = previous.safeRegion
                } else {
                    mount.screenGeometry.removeValue(forKey: key)
                    coveredFrame = placed(covered.size(.zero), in: .zero, alignment: .center, environment: environment)
                    engine.navigationRegion = visibleRegion
                }
                let render = { HiddenLayout.$active.withValue(true) { covered.render(in: coveredFrame) } }
                mount.preferences[key] = index == 0 || mount.presentedScreens.contains(key) ? render() : engine.measureUnpresentedScreen(render)
            }
            engine.navigationScreen = screen
            engine.navigationRegion = visibleRegion
            let contentFrame = placed(layout.size(region.size), in: region, alignment: .center, environment: environment)
            let visibleKey = screenKeys.last!
            mount.screenGeometry[visibleKey] = NavigationScreenGeometry(offer: region.size, contentFrame: contentFrame, safeRegion: visibleRegion)
            // A list that scrolled under the bar reports itself while it renders.
            mount.scrolledContent = nil
            mount.preferences[visibleKey] = layout.render(in: contentFrame)
            if !HiddenLayout.active { mount.bar.showScrolledContent(mount.scrolledContent) }
            mount.screenGeometry = mount.screenGeometry.filter { screenKeys.contains($0.key) }
            mount.preferences = mount.preferences.filter { screenKeys.contains($0.key) }
            mount.screenRevisions = mount.screenRevisions.filter { screenKeys.contains($0.key) }
            mount.presentedScreens.insert(screenKeys.last!)
            mount.presentedScreens.formIntersection(screenKeys)
            engine.drawingView = oldDrawingView
            engine.navigationRegion = oldRegion
            var preferences: Preferences = [:]
            var visibleToolbarIDs: Set<ObjectIdentifier> = []
            // The span of the shown items' capsules, shaped as one.
            var itemSpan = CGRect.null
            for (index, key) in screenKeys.enumerated() {
                if let value = mount.preferences[key] { merge(&preferences, value) }
                let shown = index == screenKeys.count - 1 && barHeight > 0
                var trailing = rect.maxX - 16
                for item in screens[index].toolbar {
                    let layout = item.layout
                    let alone = screens[index].toolbar.count == 1
                    let (size, capsuleWidth) = item.input.measure(layout, width: rect.width, alone: alone)
                    let y = (shown ? barFrame.minY : 0) + (44 - size.height) / 2
                    let frame = CGRect(x: trailing - (capsuleWidth + size.width) / 2, y: y, width: size.width, height: size.height)
                    engine.navigationScreen = screens[index]
                    if shown, !HiddenLayout.active, let host = engine.host {
                        let identity = ObjectIdentifier(item.node)
                        visibleToolbarIDs.insert(identity)
                        let itemView = mount.toolbarViews[identity] ?? NavigationToolbarHostingView(frame: .zero)
                        mount.toolbarViews[identity] = itemView
                        itemView.isUserInteractionEnabled = false
                        if itemView.superview !== mount.bar { mount.bar.addSubview(itemView) }
                        itemView.frame = mount.bar.convert(frame, from: host.window)
                        engine.drawingView = itemView
                        merge(&preferences, layout.render(in: frame))
                        engine.drawingView = oldDrawingView
                        if layout.count > 0 && !layout.isHidden {
                            let capsule = CGRect(x: trailing - capsuleWidth, y: barFrame.minY, width: capsuleWidth, height: 44)
                            itemSpan = itemSpan.union(mount.bar.convert(capsule, from: host.window))
                        }
                    } else {
                        let render = { HiddenLayout.$active.withValue(true) { layout.render(in: frame) } }
                        let value = index == 0 || mount.presentedScreens.contains(key) ? render() : engine.measureUnpresentedScreen(render)
                        merge(&preferences, value)
                    }
                    trailing -= capsuleWidth + 8
                }
            }
            for (key, items) in mount.previousToolbars where !screenKeys.contains(key) {
                let departing = NavigationScreen()
                departing.isVisible = false
                engine.navigationScreen = departing
                engine.measureDepartingToolbar {
                    var trailing = rect.maxX - 16
                    for item in items {
                        let layout = engine.build(item.view, node: item.node, environment: item.environment, revision: item.revision)
                        let (size, capsuleWidth) = item.measure(layout, width: rect.width, alone: items.count == 1)
                        let frame = CGRect(x: trailing - (capsuleWidth + size.width) / 2, y: (44 - size.height) / 2, width: size.width, height: size.height)
                        _ = HiddenLayout.$active.withValue(true) { layout.render(in: frame) }
                        trailing -= capsuleWidth + 8
                    }
                }
            }
            mount.previousToolbars = Dictionary(uniqueKeysWithValues: zip(screenKeys, screens.map { $0.toolbar.map(\.input) }))
            for (key, view) in mount.toolbarViews where !visibleToolbarIDs.contains(key) { view.removeFromSuperview() }
            mount.toolbarViews = mount.toolbarViews.filter { visibleToolbarIDs.contains($0.key) }
            mount.showsItemShape(itemSpan.isNull ? nil : itemSpan, dark: environment.colorScheme == .dark)
            if barHeight > 0 && hasBack && !HiddenLayout.active {
                let back = CGRect(x: barFrame.minX + 16, y: barFrame.minY, width: 44, height: 44)
                engine.tapRegions.append(.init(node: ObjectIdentifier(node), rect: back, count: 1, action: .button { mount.back() }))
            }
            if let resolvingScreen {
                let resolvingPath = mount.path
                engine.enqueueDelivery {
                    if (mount.binding?.wrappedValue ?? mount.path) == resolvingPath {
                        let removals = resolvingScreen.transferNavigationAppearance()
                        for removal in removals { removal() }
                    }
                    engine.invalidate()
                }
            }
            if !mount.didInstall {
                mount.didInstall = true
                // The initial root toolbar moves from its initial appearance into
                // its navigation-bar host. Later destinations mount directly there.
                if !legacy && !hasBack && !screen.toolbar.isEmpty {
                    let items = screen.toolbar.map(\.input)
                    engine.enqueueDelivery {
                        let removals = items.reversed().flatMap { $0.node.transferNavigationAppearance() }
                        for item in items where item.reevaluatesLabel {
                            // Reevaluate the button label when it moves into the bar host.
                            item.node.children[0]?.refreshNavigationContent()
                        }
                        for removal in removals { removal() }
                        engine.invalidate()
                    }
                }
                if refreshRoot, let root = node.children[0] {
                    root.refreshInstalledContent()
                    engine.invalidate()
                }
            }
            return preferences
        })
    }
}

// The navigation containers own their mounted layout directly, including erased path values.
extension NavigationStack: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        NavigationStackView(root: root, path: path, elementType: elementType)
            .layout(engine: engine, node: node, environment: environment, revision: revision)
    }
}
extension NavigationLink: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        NavigationLinkView(label: label, target: target).layout(engine: engine, node: node, environment: environment, revision: revision)
    }
}

private enum NavigationStackStyleKey: EnvironmentKey {
    static let defaultValue = false
}

internal nonisolated struct NavigationViewStyleView<Content: View, Style: NavigationViewStyle>: View, LayoutView {
    let content: Content
    let style: Style
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        guard style is StackNavigationViewStyle || style is DefaultNavigationViewStyle else {
            nashiUnimplemented("View.navigationViewStyle(_:)")
        }
        var environment = environment
        environment[NavigationStackStyleKey.self] = style is StackNavigationViewStyle
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

@MainActor private protocol NavigationColumns {
    var firstColumn: (any View)? { get }
}

extension TupleView: NavigationColumns {
    @MainActor fileprivate var firstColumn: (any View)? { children().first?.view }
}

extension NavigationView: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let root = (content as? any NavigationColumns)?.firstColumn ?? content
        return NavigationStackView(root: AnyView(root), path: nil, elementType: nil, legacy: true,
                                   automaticStyle: !environment[NavigationStackStyleKey.self])
            .layout(engine: engine, node: node, environment: environment, revision: revision)
    }
}

@_silgen_name("_NashiAccessibilityClientArrived")
@MainActor
private func nashiAccessibilityClientArrived() -> Bool

@_silgen_name("_NashiKeepDirection")
@MainActor
private func nashiKeepDirection(_ view: UIView)

@_silgen_name("_NashiHasDarkStyle")
@MainActor
private func nashiHasDarkStyle(_ view: UIView) -> Bool

@_silgen_name("_NashiObserveStyle")
@MainActor
private func nashiObserveStyle(_ view: UIView, _ handler: @escaping () -> Void)

@_silgen_name("_NashiConfigureHostedSheet")
@MainActor
private func nashiConfigureHostedSheet(_ controller: UIViewController)

@MainActor private final class SheetMount {
    let engine = ViewEngine()
    let controller: UIHostingController<AnyView>
    var revision: Int
    var dismissing = false
    private let fromScreen: Bool
    let fromPushedScreen: Bool

    // A sheet presented from inside a navigation screen does not take the presenter's write.
    func inherit(_ environment: EnvironmentValues) {
        var environment = environment
        if fromScreen { environment.dropAccessibilityWrite() }
        engine.inheritedEnvironment = environment
    }

    init(content: AnyView, environment: EnvironmentValues, revision: Int, screen: NavigationScreen?) {
        self.revision = revision
        fromScreen = screen != nil
        fromPushedScreen = screen?.isPushed == true
        controller = UIHostingController(rootView: content, engine: engine)
        controller.modalPresentationStyle = .formSheet
        inherit(environment)
        nashiConfigureHostedSheet(controller)
    }
}

internal nonisolated struct SheetView<Presenter: View, Content: View>: View, LayoutView {
    let presenter: Presenter
    let binding: Binding<Bool>
    let onDismiss: (() -> Void)?
    let content: () -> Content
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let shown = EvaluationContext.evaluate(on: node) { binding.wrappedValue }
        let presenterNode = node.child(0)
        if node.inputRevision >= 0 && node.inputRevision != revision && !node.hasComparedInputs {
            node.hasComparedInputs = true
            presenterNode.refreshInstalledContent()
        }
        node.inputRevision = revision
        if engine.isRendering, let owner = engine.controller, owner.viewIfLoaded?.window != nil {
            if shown {
                if let mount = node.sheet {
                    if !mount.dismissing && mount.revision != revision {
                        mount.revision = revision
                        mount.inherit(environment)
                        mount.controller.rootView = AnyView(content())
                    }
                } else if owner.presentedViewController == nil {
                    let mount = SheetMount(content: AnyView(content()), environment: environment, revision: revision,
                                           screen: engine.navigationScreen)
                    node.sheet = mount
                    node.removal = { [weak mount] in mount?.controller.dismiss(animated: false) }
                    engine.enqueueUpdate {
                        owner.present(mount.controller, animated: false)
                        engine.holdAccessibilityWrites()
                    }
                }
            } else if let mount = node.sheet, !mount.dismissing {
                mount.dismissing = true
                engine.enqueueUpdate {
                    let insets = mount.controller.view.safeAreaInsets
                    mount.controller.dismiss(animated: false) {
                        node.sheet = nil
                        node.removal = nil
                        binding.wrappedValue = false
                        onDismiss?()
                        if let host = mount.engine.host {
                            mount.engine.detachedSheetInsets = insets
                            let rect = CGRect(x: insets.left, y: insets.top,
                                              width: max(0, host.bounds.width - insets.left - insets.right),
                                              height: max(0, host.bounds.height - insets.top - insets.bottom))
                            mount.engine.render(host.root, in: rect)
                        }
                        for action in mount.engine.root.transferNavigationAppearance() { action() }
                        if !mount.fromPushedScreen { engine.holdAccessibilityWrites() }
                        engine.invalidate()
                    }
                }
            }
        }
        return engine.build(presenter, node: presenterNode, environment: environment, revision: revision)
    }
}
