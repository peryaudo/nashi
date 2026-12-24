// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/SwiftUI/ObservableEnvironment.md.

@_exported import Observation
internal import NashiRuntime

public extension View {
    nonisolated func environment<T>(_ object: T?) -> some View where T : AnyObject, T : Observable {
        nashiUnimplemented("View.environment(_:)")
    }
}

public extension Scene {
    nonisolated func environment<T>(_ object: T?) -> some Scene where T : AnyObject, T : Observable {
        nashiUnimplemented("Scene.environment(_:)")
    }
}

public extension Environment {
    init(_ objectType: Value.Type) where Value : AnyObject, Value : Observable {
        nashiUnimplemented("Environment.init(_:)")
    }

    init<T>(_ objectType: T.Type) where Value == T?, T : AnyObject, T : Observable {
        nashiUnimplemented("Environment.init(_:)")
    }
}

@dynamicMemberLookup @propertyWrapper public struct Bindable<Value> {
    public var wrappedValue: Value {
        get { nashiUnimplemented("Bindable.wrappedValue") }
        set { nashiUnimplemented("Bindable.wrappedValue") }
    }

    public var projectedValue: Bindable<Value> { nashiUnimplemented("Bindable.projectedValue") }

    public subscript<Subject>(dynamicMember keyPath: ReferenceWritableKeyPath<Value, Subject>) -> Binding<Subject> {
        nashiUnimplemented("Bindable.subscript(dynamicMember:)")
    }
}

public extension Bindable where Value : Observable {
    init(_ wrappedValue: Value) {
        nashiUnimplemented("Bindable.init(_:)")
    }

    init(wrappedValue: Value) {
        nashiUnimplemented("Bindable.init(wrappedValue:)")
    }

    init(projectedValue: Bindable<Value>) {
        nashiUnimplemented("Bindable.init(projectedValue:)")
    }
}

extension Bindable : Identifiable where Value : Identifiable {
    public var id: Value.ID { nashiUnimplemented("Bindable.id") }
}

extension Bindable : Sendable where Value : Sendable {}
