// SPDX-License-Identifier: Apache-2.0

extension Optional {
    /// A publisher of the value of this optional, if it has one.
    public var publisher: Optional<Wrapped>.Publisher {
        Optional<Wrapped>.Publisher(self)
    }

    /// The publisher of the value of an optional.
    public struct Publisher: Combine.Publisher {
        public typealias Output = Wrapped
        public typealias Failure = Never

        public let output: Optional<Wrapped>.Publisher.Output?

        public init(_ output: Optional<Wrapped>.Publisher.Output?) {
            self.output = output
        }

        public func receive<S>(subscriber: S) where Wrapped == S.Input, S: Subscriber, S.Failure == Never {
            guard let output else {
                subscriber.receive(subscription: Subscriptions.empty)
                subscriber.receive(completion: .finished)
                return
            }
            subscriber.receive(subscription: OnceSubscription(value: output, downstream: subscriber, name: "Optional"))
        }
    }
}

extension Optional.Publisher: Equatable where Wrapped: Equatable {
    public static func == (lhs: Optional<Wrapped>.Publisher, rhs: Optional<Wrapped>.Publisher) -> Bool {
        lhs.output == rhs.output
    }
}

extension Optional.Publisher where Wrapped: Equatable {
    public func contains(_ output: Optional<Wrapped>.Publisher.Output) -> Optional<Bool>.Publisher {
        .init(self.output.map { $0 == output })
    }

    public func removeDuplicates() -> Optional<Wrapped>.Publisher {
        self
    }
}

extension Optional.Publisher where Wrapped: Comparable {
    public func min() -> Optional<Wrapped>.Publisher {
        self
    }

    public func max() -> Optional<Wrapped>.Publisher {
        self
    }
}

extension Optional.Publisher {
    public func allSatisfy(_ predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Bool>.Publisher {
        .init(output.map(predicate))
    }

    public func collect() -> Optional<[Optional<Wrapped>.Publisher.Output]>.Publisher {
        .init(output.map { [$0] } ?? [])
    }

    public func compactMap<T>(_ transform: (Optional<Wrapped>.Publisher.Output) -> T?) -> Optional<T>.Publisher {
        .init(output.flatMap(transform))
    }

    public func min(by areInIncreasingOrder: (Optional<Wrapped>.Publisher.Output, Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        self
    }

    public func max(by areInIncreasingOrder: (Optional<Wrapped>.Publisher.Output, Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        self
    }

    public func contains(where predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Bool>.Publisher {
        .init(output.map(predicate))
    }

    public func count() -> Optional<Int>.Publisher {
        .init(output.map { _ in 1 })
    }

    public func dropFirst(_ count: Int = 1) -> Optional<Wrapped>.Publisher {
        precondition(count >= 0, "Optional.Publisher.dropFirst(_:) requires a count of zero or more")
        return count == 0 ? self : .init(nil)
    }

    public func drop(while predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        .init(output.flatMap { predicate($0) ? nil : $0 })
    }

    public func first() -> Optional<Wrapped>.Publisher {
        self
    }

    public func first(where predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        .init(output.flatMap { predicate($0) ? $0 : nil })
    }

    public func last() -> Optional<Wrapped>.Publisher {
        self
    }

    public func last(where predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        .init(output.flatMap { predicate($0) ? $0 : nil })
    }

    public func filter(_ isIncluded: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        .init(output.flatMap { isIncluded($0) ? $0 : nil })
    }

    public func ignoreOutput() -> Empty<Optional<Wrapped>.Publisher.Output, Optional<Wrapped>.Publisher.Failure> {
        Empty()
    }

    public func map<T>(_ transform: (Optional<Wrapped>.Publisher.Output) -> T) -> Optional<T>.Publisher {
        .init(output.map(transform))
    }

    public func output(at index: Int) -> Optional<Wrapped>.Publisher {
        precondition(index >= 0, "Optional.Publisher.output(at:) requires an index of zero or more")
        return index == 0 ? self : .init(nil)
    }

    public func output<R>(in range: R) -> Optional<Wrapped>.Publisher where R: RangeExpression, R.Bound == Int {
        let positions = range.relative(to: Int.min..<Int.max)
        precondition(positions.upperBound < Int.max - 1, "Optional.Publisher.output(in:) requires a range that ends before Int.max - 1")
        return range.contains(0) ? self : .init(nil)
    }

    public func prefix(_ maxLength: Int) -> Optional<Wrapped>.Publisher {
        precondition(maxLength >= 0, "Optional.Publisher.prefix(_:) requires a length of zero or more")
        return maxLength > 0 ? self : .init(nil)
    }

    public func prefix(while predicate: (Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        .init(output.flatMap { predicate($0) ? $0 : nil })
    }

    public func reduce<T>(_ initialResult: T, _ nextPartialResult: (T, Optional<Wrapped>.Publisher.Output) -> T) -> Optional<T>.Publisher {
        .init(output.map { nextPartialResult(initialResult, $0) })
    }

    public func scan<T>(_ initialResult: T, _ nextPartialResult: (T, Optional<Wrapped>.Publisher.Output) -> T) -> Optional<T>.Publisher {
        .init(output.map { nextPartialResult(initialResult, $0) })
    }

    public func removeDuplicates(by predicate: (Optional<Wrapped>.Publisher.Output, Optional<Wrapped>.Publisher.Output) -> Bool) -> Optional<Wrapped>.Publisher {
        self
    }

    public func replaceError(with output: Optional<Wrapped>.Publisher.Output) -> Optional<Optional<Wrapped>.Publisher.Output>.Publisher {
        self
    }

    public func replaceEmpty(with output: Optional<Wrapped>.Publisher.Output) -> Just<Wrapped> {
        Just(self.output ?? output)
    }

    public func retry(_ times: Int) -> Optional<Wrapped>.Publisher {
        self
    }
}

/// The subscription of one subscriber of a publisher of one value (`Optional.Publisher` and
/// `Result.Publisher` with a value): the first request delivers the value and the completion, and
/// the subscription lets go of the subscriber then or when it is cancelled.
final class OnceSubscription<Downstream>: Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    private let value: Downstream.Input
    private let name: String
    private var downstream: Downstream?

    init(value: Downstream.Input, downstream: Downstream, name: String) {
        self.value = value
        self.downstream = downstream
        self.name = name
    }

    func request(_ demand: Subscribers.Demand) {
        precondition(demand > 0, "\(name): a subscription request must be for at least one value")
        guard let downstream else { return }
        self.downstream = nil
        _ = downstream.receive(value)
        downstream.receive(completion: .finished)
    }

    func cancel() {
        downstream = nil
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        Mirror(self, unlabeledChildren: [value])
    }

    var playgroundDescription: Any {
        description
    }
}
