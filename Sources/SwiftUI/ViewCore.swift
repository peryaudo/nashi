// SPDX-License-Identifier: Apache-2.0

@_spi(Reflection) import Swift
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
internal import NashiRuntime

private func equal(_ lhs: Any, _ rhs: Any) -> Bool {
    guard type(of: lhs) == type(of: rhs) else { return false }
    if let lhs = lhs as? any MountProperty { return lhs.sameInput(as: rhs) }
    if let lhs = lhs as? any Equatable {
        func compare<T: Equatable>(_ lhs: T) -> Bool { (rhs as? T) == lhs }
        return compare(lhs)
    }
    let a = Mirror(reflecting: lhs), b = Mirror(reflecting: rhs)
    if a.displayStyle == .class { return (lhs as AnyObject) === (rhs as AnyObject) }
    guard a.children.count == b.children.count else { return false }
    if a.children.isEmpty { return a.displayStyle == .struct || a.displayStyle == .tuple }
    return zip(a.children, b.children).allSatisfy { equal($0.value, $1.value) }
}

internal enum EvaluationContext {
    @TaskLocal static var node: ViewNode?
}

internal final class WeakNode {
    weak var value: ViewNode?
    init(_ value: ViewNode) { self.value = value }
}

internal final class BindingDependencies {
    private let lock = NSLock()
    private var readers: [ObjectIdentifier: WeakNode] = [:]

    func record() {
        if let node = EvaluationContext.node {
            lock.withLock { readers[ObjectIdentifier(node)] = WeakNode(node) }
        }
    }

    func invalidate() {
        let targets = lock.withLock {
            readers = readers.filter { $0.value.value != nil }
            return readers.values.compactMap { $0.value }
        }
        for target in targets { target.invalidate() }
    }
}

internal protocol MountProperty {
    func sameInput(as other: Any) -> Bool
    @MainActor mutating func mount(on node: ViewNode, slot: Int, environment: EnvironmentValues)
}

@usableFromInline internal final class StateStorage<Value> {
    let initial: Value
    private var storedValue: Value
    private let lock = NSRecursiveLock()
    private weak var node: ViewNode?
    private var readers: [ObjectIdentifier: WeakNode] = [:]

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
            }
            return storedValue
        }
    }

    func write(_ value: Value) {
        let targets = lock.withLock {
            guard node != nil, !equal(storedValue, value) else { return [ViewNode]() }
            storedValue = value
            readers = readers.filter { $0.value.value != nil }
            return readers.values.compactMap { $0.value }
        }
        for reader in targets { reader.invalidate() }
    }

    @MainActor func attach(to node: ViewNode) {
        lock.withLock { self.node = node }
    }
}

@usableFromInline internal final class EnvironmentStorage<Value> {
    let keyPath: KeyPath<EnvironmentValues, Value>
    var environment = EnvironmentValues()
    var wasRead = false
    init(_ keyPath: KeyPath<EnvironmentValues, Value>) { self.keyPath = keyPath }
    func sameInput(as other: Any) -> Bool {
        (other as? EnvironmentStorage<Value>)?.keyPath == keyPath
    }
    func read() -> Value {
        wasRead = true
        return environment[keyPath: keyPath]
    }
    @MainActor func mount(on node: ViewNode, slot: Int, environment: EnvironmentValues) {
        if let old = node.environments[slot] as? EnvironmentStorage<Value>, old.wasRead {
            wasRead = true
            if !equal(old.environment[keyPath: keyPath], environment[keyPath: keyPath]) {
                node.dirty = true
            }
        }
        self.environment = environment
        node.environments[slot] = self
    }
}

extension State: MountProperty {
    internal func sameInput(as other: Any) -> Bool {
        guard let other = other as? State<Value> else { return false }
        return storage.sameInput(as: other.storage)
    }
    @MainActor internal mutating func mount(on node: ViewNode, slot: Int, environment: EnvironmentValues) {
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
    @MainActor internal mutating func mount(on node: ViewNode, slot: Int, environment: EnvironmentValues) {
        storage = EnvironmentStorage(storage.keyPath)
        storage.mount(on: node, slot: slot, environment: environment)
    }
}

@MainActor internal final class ViewNode {
    var states: [Int: Any] = [:]
    var environments: [Int: Any] = [:]
    var dirty = true
    weak var engine: ViewEngine?
    var previous: (any View)?
    var inputRevision = -1
    var bodyRevision = -1
    var body: (any View)?
    var children: [AnyHashable: ViewNode] = [:]
    var visited: Set<AnyHashable> = []
    var preference: Any?
    var geometry: CGRect?
    init(engine: ViewEngine?) { self.engine = engine }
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
        visited.insert(key)
        if let child = children[key] { return child }
        let child = ViewNode(engine: engine)
        children[key] = child
        return child
    }
    func resetVisits() { visited.removeAll() }
    func finishVisits() { children = children.filter { visited.contains($0.key) } }
}

private struct Child {
    let key: AnyHashable
    let view: any View
}

@MainActor private protocol ContainerView {
    func children() -> [Child]
}

extension AnyView: ContainerView {
    @MainActor fileprivate func children() -> [Child] {
        [Child(key: "\(branch ?? -1):\(type(of: value))", view: value)]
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
        data.map { element in Child(key: identify(element), view: content(element)) }
    }
}

internal nonisolated struct IdentityView<Content: View, ID: Hashable>: View, ContainerView {
    let content: Content
    let id: ID
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func children() -> [Child] { [Child(key: id, view: content)] }
}

private struct PreferenceValue {
    var value: Any
    let reduce: (Any, Any) -> Any
}
private typealias Preferences = [ObjectIdentifier: PreferenceValue]

@MainActor private struct ViewLayout {
    var count = 0
    var draw: @MainActor (CGRect) -> Preferences = { _ in [:] }
    var finish: @MainActor (Preferences) -> Preferences = { $0 }

    func render(in rect: CGRect) -> Preferences {
        finish(draw(rect))
    }
}

private func merge(_ target: inout Preferences, _ source: Preferences) {
    for (key, value) in source {
        if var old = target[key] {
            old.value = old.reduce(old.value, value.value)
            target[key] = old
        } else { target[key] = value }
    }
}

@MainActor private protocol LayoutView {
    func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout
}
extension _ViewModifier_Content: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(value, node: node.child(0), environment: environment, revision: revision)
        return ViewLayout(count: child.count == 0 ? 0 : 1, draw: child.render)
    }
}

extension ModifiedContent: LayoutView where Content: View, Modifier: ViewModifier {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        // A modifier whose body is the content placeholder has no separate body to evaluate.
        if Modifier.Body.self == Modifier.Content.self {
            return engine.build(content, node: node.child(0), environment: environment, revision: revision)
        }
        let mounted = engine.prepare(modifier, node: node, environment: environment)
        if node.dirty || node.previous == nil || (node.inputRevision != revision && !equal(node.previous!, self)) {
            node.dirty = false
            node.previous = self
            node.bodyRevision = engine.nextRevision()
            node.body = EvaluationContext.$node.withValue(node) {
                engine.updated(mounted).body(content: _ViewModifier_Content<Modifier>(value: content))
            }
        }
        node.inputRevision = revision
        return engine.build(node.body!, node: node.child(0), environment: environment, revision: node.bodyRevision)
    }
}

internal nonisolated struct EnvironmentView<Content: View>: View, LayoutView {
    let content: Content
    let transform: (inout EnvironmentValues) -> Void
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var next = environment
        transform(&next)
        return engine.build(content, node: node.child(0), environment: next, revision: revision)
    }
}
internal nonisolated struct PreferenceView<Content: View, Key: PreferenceKey>: View, LayoutView {
    let content: Content
    let value: Key.Value
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        let finish = result.finish
        result.finish = { preferences in
            var preferences = finish(preferences)
            preferences[ObjectIdentifier(Key.self)] = PreferenceValue(value: value) { lhs, rhs in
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
            let value = preferences[ObjectIdentifier(Key.self)]?.value as? Key.Value ?? Key.defaultValue
            if (node.preference as? Key.Value) != value {
                node.preference = value
                action(value)
            }
            return preferences
        }
        return result
    }
}
extension GeometryReader: LayoutView {
    @MainActor fileprivate func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        ViewLayout(count: 1, draw: { rect in
            if node.geometry != rect || node.body == nil || node.inputRevision != revision {
                node.inputRevision = revision
                node.bodyRevision = engine.nextRevision()
                node.geometry = rect
                node.body = content(GeometryProxy(rect: rect))
            }
            return engine.build(node.body!, node: node.child(0), environment: environment, revision: node.bodyRevision).render(in: rect)
        })
    }
}

@MainActor internal final class ViewEngine {
    weak var host: HostingView?
    lazy var root = ViewNode(engine: self)
    private var revision = 0
    private var colorLayers: [CALayer] = []
    var rootRevision = 0
    func nextRevision() -> Int { revision += 1; return revision }
    private var layoutScheduled = false
    func invalidate() {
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
    func render(_ view: any View, in rect: CGRect) {
        for layer in colorLayers { layer.removeFromSuperlayer() }
        colorLayers.removeAll()
        _ = build(view, node: root, environment: EnvironmentValues(), revision: rootRevision).render(in: rect)
        finish(root)
    }
    private func finish(_ node: ViewNode) {
        node.finishVisits()
        for child in node.children.values { finish(child) }
    }
    fileprivate func build(_ view: any View, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        node.resetVisits()
        if view is EmptyView { return ViewLayout() }
        if let color = view as? Color {
            return ViewLayout(count: 1, draw: { rect in
                if let host = self.host {
                    let layer = CALayer()
                    layer.frame = host.convert(rect, from: host.window)
                    layer.backgroundColor = color.color.cgColor
                    host.layer.addSublayer(layer)
                    self.colorLayers.append(layer)
                }
                return [:]
            })
        }
        if let special = view as? any LayoutView {
            return special.layout(engine: self, node: node, environment: environment, revision: revision)
        }
        if let container = view as? any ContainerView {
            let children = container.children().map { child in
                build(child.view, node: node.child(child.key), environment: environment, revision: revision)
            }
            // ViewCore S1 and S3: the implicit vertical layout separates visible children by 8 points.
            let count = children.reduce(0) { $0 + $1.count }
            return ViewLayout(count: count, draw: { rect in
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
        return buildBody(view, node: node, environment: environment, revision: revision)
    }

    // Swift's reflection key paths preserve the concrete value type when updating a copied view.
    // The ignoreUnknown option is bit 1 in the official Swift ReflectionMirror.swift.
    // Construct it locally because the SPI exposes its shared option as a mutable static variable.
    fileprivate func prepare<V>(_ input: V, node: ViewNode, environment: EnvironmentValues) -> V {
        var mounted = input
        var slot = 0
        _forEachFieldWithKeyPath(of: V.self, options: _EachFieldOptions(rawValue: 1 << 1)) { _, path in
            defer { slot += 1 }
            if let property = mounted[keyPath: path] as? any MountProperty {
                @MainActor func mount<P: MountProperty>(_ value: P) {
                    guard let writable = path as? WritableKeyPath<V, P> else { return }
                    var property = value
                    property.mount(on: node, slot: slot, environment: environment)
                    mounted[keyPath: writable] = property
                }
                mount(property)
            }
            return true
        }
        return mounted
    }

    fileprivate func updated<V>(_ input: V) -> V {
        var view = input
        _forEachFieldWithKeyPath(of: V.self, options: _EachFieldOptions(rawValue: 1 << 1)) { _, path in
            if let property = view[keyPath: path] as? any DynamicProperty {
                func update<P: DynamicProperty>(_ value: P) {
                    guard let writable = path as? WritableKeyPath<V, P> else { return }
                    var property = value
                    property.update()
                    view[keyPath: writable] = property
                }
                update(property)
            }
            return true
        }
        return view
    }

    private func buildBody<V: View>(_ input: V, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let mounted = prepare(input, node: node, environment: environment)
        if node.dirty || node.previous == nil || (node.inputRevision != revision && !equal(node.previous!, input)) {
            node.bodyRevision = nextRevision()
            node.dirty = false
            node.previous = input
            node.body = EvaluationContext.$node.withValue(node) { updated(mounted).body }
        }
        node.inputRevision = revision
        return build(node.body!, node: node.child(0), environment: environment, revision: node.bodyRevision)
    }
}

@MainActor internal final class HostingView: UIView {
    let engine = ViewEngine()
    var root: any View { didSet { engine.rootRevision = engine.nextRevision(); engine.invalidate() } }
    init(root: any View) {
        self.root = root
        super.init(frame: UIScreen.main.bounds)
        backgroundColor = .white
        engine.host = self
    }
    required init?(coder: NSCoder) { nashiUnimplemented("HostingView.init(coder:)") }
    private var opaque = true
    override var isOpaque: Bool { get { opaque } set { opaque = newValue } }
    override func didMoveToWindow() { super.didMoveToWindow(); setNeedsLayout() }
    override func layoutSubviews() {
        guard let window else { return }
        let safe = safeAreaInsets
        let rect = CGRect(x: safe.left, y: safe.top,
                          width: max(0, bounds.width - safe.left - safe.right),
                          height: max(0, bounds.height - safe.top - safe.bottom))
        engine.render(root, in: convert(rect, to: window))
    }
}
