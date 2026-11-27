// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Optional {
    /// A publisher of the value of this optional, if it has one.
    public var publisher: Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.publisher")
    }

    /// The publisher of the value of an optional.
    public struct Publisher: Combine.Publisher {
        public typealias Output = Wrapped
        public typealias Failure = Never

        public let output: Optional<Wrapped>.Publisher.Output?

        public init(_ output: Optional<Wrapped>.Publisher.Output?) {
            nashiUnimplemented("Optional.Publisher.init(_:)")
        }

        public func receive<S>(subscriber: S) where Wrapped == S.Input, S: Subscriber, S.Failure == Never {
            nashiUnimplemented("Optional.Publisher.receive(subscriber:)")
        }
    }
}

extension Optional.Publisher: Equatable where Wrapped: Equatable {
    public static func == (lhs: Optional<Wrapped>.Publisher, rhs: Optional<Wrapped>.Publisher) -> Bool {
        nashiUnimplemented("Optional.Publisher.==(_:_:)")
    }
}

extension Optional.Publisher where Wrapped: Equatable {
    public func contains(_ output: Optional<Wrapped>.Publisher.Output) -> Optional<Bool>.Publisher {
        nashiUnimplemented("Optional.Publisher.contains(_:)")
    }

    public func removeDuplicates() -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.removeDuplicates()")
    }
}

extension Optional.Publisher where Wrapped: Comparable {
    public func min() -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.min()")
    }

    public func max() -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.max()")
    }
}

extension Optional.Publisher {
    public func allSatisfy(_ predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Bool>.Publisher {
        nashiUnimplemented("Optional.Publisher.allSatisfy(_:)")
    }

    public func collect() -> Optional<[Optional<Wrapped>.Publisher.Output]>.Publisher {
        nashiUnimplemented("Optional.Publisher.collect()")
    }

    public func compactMap<T>(_ transform: (Optional<Wrapped>.Publisher.Output) -> T?) -> Optional<T>.Publisher {
        nashiUnimplemented("Optional.Publisher.compactMap(_:)")
    }

    public func min(by areInIncreasingOrder: (Optional<Wrapped>.Publisher.Output, Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.min(by:)")
    }

    public func max(by areInIncreasingOrder: (Optional<Wrapped>.Publisher.Output, Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.max(by:)")
    }

    public func contains(where predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Bool>.Publisher {
        nashiUnimplemented("Optional.Publisher.contains(where:)")
    }

    public func count() -> Optional<Int>.Publisher {
        nashiUnimplemented("Optional.Publisher.count()")
    }

    public func dropFirst(_ count: Int = 1) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.dropFirst(_:)")
    }

    public func drop(while predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.drop(while:)")
    }

    public func first() -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.first()")
    }

    public func first(where predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.first(where:)")
    }

    public func last() -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.last()")
    }

    public func last(where predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.last(where:)")
    }

    public func filter(_ isIncluded: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.filter(_:)")
    }

    public func ignoreOutput() -> Empty<Optional<Wrapped>.Publisher.Output, Optional<Wrapped>.Publisher.Failure> {
        nashiUnimplemented("Optional.Publisher.ignoreOutput()")
    }

    public func map<T>(_ transform: (Optional<Wrapped>.Publisher.Output) -> T) -> Optional<T>.Publisher {
        nashiUnimplemented("Optional.Publisher.map(_:)")
    }

    public func output(at index: Int) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.output(at:)")
    }

    public func output<R>(in range: R) -> Optional<Wrapped>.Publisher where R: RangeExpression, R.Bound == Int {
        nashiUnimplemented("Optional.Publisher.output(in:)")
    }

    public func prefix(_ maxLength: Int) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.prefix(_:)")
    }

    public func prefix(while predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.prefix(while:)")
    }

    public func reduce<T>(_ initialResult: T, _ nextPartialResult: (T, Optional<Wrapped>.Publisher.Output) -> T) -> Optional<T>.Publisher {
        nashiUnimplemented("Optional.Publisher.reduce(_:_:)")
    }

    public func scan<T>(_ initialResult: T, _ nextPartialResult: (T, Optional<Wrapped>.Publisher.Output) -> T) -> Optional<T>.Publisher {
        nashiUnimplemented("Optional.Publisher.scan(_:_:)")
    }

    public func removeDuplicates(by predicate: (Optional<Wrapped>.Publisher.Output, Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.removeDuplicates(by:)")
    }

    public func replaceError(with output: Optional<Wrapped>.Publisher.Output) -> Optional<Optional<Wrapped>.Publisher.Output>.Publisher {
        nashiUnimplemented("Optional.Publisher.replaceError(with:)")
    }

    public func replaceEmpty(with output: Optional<Wrapped>.Publisher.Output) -> Just<Wrapped> {
        nashiUnimplemented("Optional.Publisher.replaceEmpty(with:)")
    }

    public func retry(_ times: Int) -> Optional<Wrapped>.Publisher {
        nashiUnimplemented("Optional.Publisher.retry(_:)")
    }
}
