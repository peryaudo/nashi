// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/SwiftUI/ObservableEnvironment.md.

@_exported import Observation
@_spi(SwiftUI) import Observation
import Foundation
internal import NashiRuntime

// The environment holds one object per static type.
private struct ObservableObjectKey<T: AnyObject>: EnvironmentKey {
    static var defaultValue: T? { nil }
}

// The argument that makes a generic subscript usable in a key path.
private struct ObjectIndex<T>: Hashable {}

private extension EnvironmentValues {
    subscript<T: AnyObject>(optionalObject _: ObjectIndex<T>) -> T? {
        get { self[ObservableObjectKey<T>.self] }
        set { self[ObservableObjectKey<T>.self] = newValue }
    }

    subscript<T: AnyObject>(requiredObject _: ObjectIndex<T>) -> T {
        guard let object = self[ObservableObjectKey<T>.self] else {
            preconditionFailure("No Observable object of type \(T.self) found in the environment")
        }
        return object
    }
}

private func requiredObjectKeyPath<T: AnyObject & Observable>(_: T.Type) -> AnyKeyPath {
    \EnvironmentValues[requiredObject: ObjectIndex<T>()]
}

private protocol OptionalObject {
    static var environmentKeyPath: AnyKeyPath { get }
}

extension Optional: OptionalObject where Wrapped: AnyObject, Wrapped: Observable {
    fileprivate static var environmentKeyPath: AnyKeyPath { \EnvironmentValues[optionalObject: ObjectIndex<Wrapped>()] }
}

extension EnvironmentStorage {
    // A view with an object property, optional or not, is evaluated once more the first time its
    // input is revisited, whether or not it reads the object or one is there.
    @MainActor func refreshObjectReader(on node: ViewNode, slot: [Int]) {
        guard readsObject, node.refreshedConstants.insert(slot).inserted else { return }
        node.dirty = true
    }

    private var readsObject: Bool {
        if let type = Value.self as? any OptionalObject.Type { return type.environmentKeyPath == keyPath }
        if let type = Value.self as? any (AnyObject & Observable).Type { return requiredObjectKeyPath(type) == keyPath }
        return false
    }
}

// Read by every tracked evaluation. Reporting a change of it hands over the registration,
// which the library otherwise keeps to itself until a property changes.
private final class Sentinel: Observable, Sendable {
    private let registrar = ObservationRegistrar()
    var value: Void { () }
    func read() { registrar.access(self, keyPath: \.value) }
    func report() { registrar.willSet(self, keyPath: \.value) }
}

private struct PropertyRead: Hashable {
    let object: ObjectIdentifier
    let property: AnyKeyPath
}

// What one evaluation observes. A change of any of it, or the release of this object, ends it.
private final class ObservationRegistration: @unchecked Sendable {
    private let lock = NSLock()
    private var tracking: ObservationTracking?
    private var changed = false
    var reads: Set<PropertyRead> = []
    var fired: Bool { lock.withLock { changed } }

    func receive(_ tracking: ObservationTracking, onChange: () -> Void) {
        if tracking.changed == \Sentinel.value {
            self.tracking = tracking
            reads = Self.reads(of: tracking)
        } else {
            tracking.cancel()
            lock.withLock { changed = true }
            onChange()
        }
    }

    // The toolchain's library tells what a registration observes through no interface.
    private static func reads(of tracking: ObservationTracking) -> Set<PropertyRead> {
        guard let entries = Mirror(reflecting: tracking).descendant("list", "entries") as? [ObjectIdentifier: Any] else {
            preconditionFailure("Observation's access list has another layout")
        }
        var reads: Set<PropertyRead> = []
        for (object, entry) in entries {
            guard let properties = Mirror(reflecting: entry).descendant("properties") as? Set<AnyKeyPath> else {
                preconditionFailure("Observation's access entry has another layout")
            }
            for property in properties where property != \Sentinel.value {
                reads.insert(PropertyRead(object: object, property: property))
            }
        }
        return reads
    }

    deinit { tracking?.cancel() }
}

// A node's registrations for each closure it evaluates: the latest one, and those since a change
// that observe something the newer ones do not. A change of any of them ends all.
internal final class ObservedReads: @unchecked Sendable {
    private var sites: [AnyHashable: (latest: ObservationRegistration, earlier: [ObservationRegistration])] = [:]

    private var revisions: [AnyHashable: Int] = [:]

    // The content a closure makes again after a change is a new input to the views in it.
    func revise(at site: AnyHashable, _ revision: Int) { revisions[site] = revision }
    func revision(at site: AnyHashable, else current: Int) -> Int { max(current, revisions[site] ?? current) }

    // Whether a change has reached the closure at the site since its last evaluation.
    func changed(at site: AnyHashable) -> Bool {
        guard let reads = sites[site] else { return false }
        return reads.latest.fired || reads.earlier.contains { $0.fired }
    }

    func observe<T>(at site: AnyHashable, onChange: @escaping @Sendable () -> Void, _ body: () -> T) -> T {
        let sentinel = Sentinel()
        let next = ObservationRegistration()
        let result = withObservationTracking({
            sentinel.read()
            return body()
        }, willSet: { [weak next] tracking in next?.receive(tracking, onChange: onChange) })
        sentinel.report()
        var earlier: [ObservationRegistration] = []
        if let last = sites[site], !changed(at: site) {
            var covered = next.reads
            for registration in [last.latest] + last.earlier where !registration.reads.isSubset(of: covered) {
                covered.formUnion(registration.reads)
                earlier.append(registration)
            }
        }
        sites[site] = (next, earlier)
        return result
    }
}

extension ViewNode {
    // A change of a property that the closure read evaluates the node again.
    nonisolated func observing<T>(_ site: AnyHashable, _ body: () -> T) -> T {
        observedReads.observe(at: site, onChange: { [weak self] in self?.inputChanged() }, body)
    }

    // The presentation depends on the value; the view that owns it does not.
    func presentationValue(of binding: Binding<Bool>) -> Bool {
        EvaluationContext.mountedBindingRead.withValue(true) {
            EvaluationContext.evaluate(on: self) { binding.wrappedValue }
        }
    }

    // Whether this is the first update of a sheet's presenter. Presenting is one, though the
    // owner of the binding is not evaluated again.
    func updatesPresenter(revision: Int, shown: Bool) -> Bool {
        let presents = updateValue as? Bool == false && shown
        updateValue = shown
        return inputRevision >= 0 && (inputRevision != revision || presents) && !hasComparedInputs
    }

    var sheetContentChanged: Bool { observedReads.changed(at: "sheet") }

    func sheetContent<Content: View>(_ content: () -> Content) -> AnyView {
        // The state the closure reads is the presenter's, so that a change of it reaches the content.
        AnyView(EvaluationContext.evaluate(on: self) { observing("sheet", content) })
    }

    func destinationChanged(_ key: AnyHashable) -> Bool { observedReads.changed(at: key) }

    func makeDestination(_ key: AnyHashable, engine: ViewEngine, _ make: () -> any View) -> any View {
        if destinationChanged(key) { observedReads.revise(at: key, engine.nextRevision()) }
        return observing(key, make)
    }

    func screenRevision(_ key: AnyHashable, else current: Int) -> Int { observedReads.revision(at: key, else: current) }
}

public extension View {
    nonisolated func environment<T>(_ object: T?) -> some View where T : AnyObject, T : Observable {
        EnvironmentValueView(content: self, keyPath: \EnvironmentValues[optionalObject: ObjectIndex<T>()], value: object)
    }
}

private nonisolated struct ObjectScene<Content: Scene, T: AnyObject & Observable>: Scene, LaunchScene {
    let content: Content
    let object: T?
    var body: Never { nashiUnimplemented("PrimitiveScene.body") }
    @MainActor func firstContent(in evaluation: SceneEvaluation, node: ViewNode) -> (any View)? {
        var environment = evaluation.environment
        environment[optionalObject: ObjectIndex<T>()] = object
        let inner = SceneEvaluation(engine: evaluation.engine, environment: environment)
        func placing<V: View>(_ view: V) -> any View { view.environment(object) }
        return inner.content(of: content, parent: node).map { placing($0) }
    }
}

public extension Scene {
    nonisolated func environment<T>(_ object: T?) -> some Scene where T : AnyObject, T : Observable {
        ObjectScene(content: self, object: object)
    }
}

public extension Environment {
    init(_ objectType: Value.Type) where Value : AnyObject, Value : Observable {
        self.init(\EnvironmentValues[requiredObject: ObjectIndex<Value>()])
    }

    init<T>(_ objectType: T.Type) where Value == T?, T : AnyObject, T : Observable {
        self.init(\EnvironmentValues[optionalObject: ObjectIndex<T>()])
    }
}

@dynamicMemberLookup @propertyWrapper public struct Bindable<Value> {
    // Stored under another name: a stored `wrappedValue` would add an internal initializer of that label.
    private var object: Value

    public var wrappedValue: Value {
        get { object }
        set { object = newValue }
    }

    public var projectedValue: Bindable<Value> { self }

    // In the type's body, or a view's memberwise initializer does not take the wrapped value.
    public init(wrappedValue: Value) where Value : Observable {
        object = wrappedValue
    }

    public subscript<Subject>(dynamicMember keyPath: ReferenceWritableKeyPath<Value, Subject>) -> Binding<Subject> {
        let object = object
        // A reference-writable root is a class instance. Reading the initial value is a dependency.
        return Binding(read: { object[keyPath: keyPath] }, write: { object[keyPath: keyPath] = $0 },
                       initial: object[keyPath: keyPath],
                       location: BindingLocation(root: object as AnyObject, path: [.member(keyPath)]))
    }
}

public extension Bindable where Value : Observable {
    init(_ wrappedValue: Value) {
        self.object = wrappedValue
    }

    init(projectedValue: Bindable<Value>) {
        self = projectedValue
    }
}

extension Bindable : Identifiable where Value : Identifiable {
    public var id: Value.ID { wrappedValue.id }
}

extension Bindable : Sendable where Value : Sendable {}
