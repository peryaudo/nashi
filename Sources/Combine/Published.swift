// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A property wrapper that publishes the values of a property of a class.
@propertyWrapper
public struct Published<Value> {
    public init(wrappedValue: Value) {
        nashiUnimplemented("Published.init(wrappedValue:)")
    }

    public init(initialValue: Value) {
        nashiUnimplemented("Published.init(initialValue:)")
    }

    /// The property wrapper attribute requires this member; the wrapper is used through the
    /// subscript below, which only a property of a class reaches.
    @available(*, unavailable, message: "@Published is only available on properties of classes")
    public var wrappedValue: Value {
        get { nashiUnimplemented("Published.wrappedValue") }
        set { nashiUnimplemented("Published.wrappedValue") }
    }

    /// What the compiler calls to read and write a wrapped property of a class instance.
    public static subscript<EnclosingSelf: AnyObject>(
        _enclosingInstance object: EnclosingSelf,
        wrapped wrappedKeyPath: ReferenceWritableKeyPath<EnclosingSelf, Value>,
        storage storageKeyPath: ReferenceWritableKeyPath<EnclosingSelf, Published<Value>>
    ) -> Value {
        get { nashiUnimplemented("Published.subscript(_enclosingInstance:wrapped:storage:)") }
        set { nashiUnimplemented("Published.subscript(_enclosingInstance:wrapped:storage:)") }
    }

    /// The publisher the `$` prefix of the property gives.
    public var projectedValue: Published<Value>.Publisher {
        mutating get { nashiUnimplemented("Published.projectedValue") }
        set { nashiUnimplemented("Published.projectedValue") }
    }

    /// The publisher of a property marked with `@Published`.
    public struct Publisher: Combine.Publisher {
        public typealias Output = Value
        public typealias Failure = Never

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, Value == S.Input {
            nashiUnimplemented("Published.Publisher.receive(subscriber:)")
        }
    }
}

extension Publisher where Failure == Never {
    /// Assigns each element to a property marked with `@Published`, for as long as that property lives.
    public func assign(to published: inout Published<Output>.Publisher) {
        nashiUnimplemented("Publisher.assign(to:)")
    }
}
