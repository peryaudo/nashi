// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/SwiftUI/ObservableEnvironment.md.

@_exported import Observation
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

extension EvaluationContext {
    // A change of a property that the evaluation read evaluates the node again. A registration
    // lasts until it fires, so an object that was replaced still reaches its earlier readers.
    static func observingObjects<T>(for node: ViewNode, _ body: () -> T) -> T {
        withObservationTracking(body) { [weak node] in node?.inputChanged() }
    }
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
