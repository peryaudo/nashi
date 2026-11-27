// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher of the elements of a sequence.
    public struct Sequence<Elements, Failure>: Publisher where Elements: Swift.Sequence, Failure: Error {
        public typealias Output = Elements.Element

        public let sequence: Elements

        public init(sequence: Elements) {
            self.sequence = sequence
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Elements.Element == S.Input {
            SequenceSubscription.attach(subscriber, to: sequence, completion: nil, name: "Sequence")
        }
    }
}

/// The subscription of one subscriber of a sequence publisher or a record publisher.
///
/// The iterator is made and asked for its first element before the subscriber is handed the
/// subscription; each element is delivered after the iterator was asked for the one behind it, so
/// the completion comes with the last element. A sequence without elements gets
/// `Subscriptions.empty` and the completion at once.
final class SequenceSubscription<Downstream, Elements>: Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber, Elements: Swift.Sequence, Downstream.Input == Elements.Element {
    private let name: String
    /// The completion of a record; `nil` for a sequence publisher, which finishes.
    private let recordedCompletion: Subscribers.Completion<Downstream.Failure>?
    private var sequence: Elements?
    private var iterator: Elements.Iterator?
    private var upcoming: Elements.Element?
    private var downstream: Downstream?
    private var pending = Subscribers.Demand.none
    private var delivering = false

    private init(downstream: Downstream, sequence: Elements, iterator: Elements.Iterator, first: Elements.Element, completion: Subscribers.Completion<Downstream.Failure>?, name: String) {
        self.downstream = downstream
        self.sequence = sequence
        self.iterator = iterator
        self.upcoming = first
        self.recordedCompletion = completion
        self.name = name
    }

    static func attach(_ subscriber: Downstream, to sequence: Elements, completion: Subscribers.Completion<Downstream.Failure>?, name: String) {
        var iterator = sequence.makeIterator()
        guard let first = iterator.next() else {
            subscriber.receive(subscription: Subscriptions.empty)
            subscriber.receive(completion: completion ?? .finished)
            return
        }
        let subscription = SequenceSubscription(downstream: subscriber, sequence: sequence, iterator: iterator, first: first, completion: completion, name: name)
        subscriber.receive(subscription: subscription)
    }

    func request(_ demand: Subscribers.Demand) {
        precondition(demand > 0, "\(name): a subscription request must be for at least one value")
        guard downstream != nil else { return }
        pending += demand
        guard !delivering else { return }
        delivering = true
        defer { delivering = false }
        while pending > 0, let downstream, let value = upcoming {
            let following = iterator?.next()
            upcoming = following
            pending -= 1
            pending += downstream.receive(value)
            if following == nil {
                terminate()
                downstream.receive(completion: recordedCompletion ?? .finished)
                return
            }
        }
    }

    func cancel() {
        terminate()
    }

    private func terminate() {
        downstream = nil
        sequence = nil
        iterator = nil
        upcoming = nil
    }

    var description: String {
        sequence.map { "\($0)" } ?? name
    }

    var customMirror: Mirror {
        if let recordedCompletion {
            return Mirror(self, children: ["sequence": sequence as Any, "completion": recordedCompletion])
        }
        return Mirror(self, children: ["sequence": sequence as Any])
    }

    var playgroundDescription: Any {
        description
    }
}

extension Publishers.Sequence: Equatable where Elements: Equatable {
    public static func == (lhs: Publishers.Sequence<Elements, Failure>, rhs: Publishers.Sequence<Elements, Failure>) -> Bool {
        lhs.sequence == rhs.sequence
    }
}

extension Sequence {
    /// A publisher of the elements of this sequence.
    public var publisher: Publishers.Sequence<Self, Never> {
        Publishers.Sequence(sequence: self)
    }
}

extension Publishers.Sequence {
    public func allSatisfy(_ predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Result<Bool, Failure>.Publisher {
        .init(.success(sequence.allSatisfy(predicate)))
    }

    public func tryAllSatisfy(_ predicate: (Publishers.Sequence<Elements, Failure>.Output) throws -> Bool) -> Result<Bool, any Error>.Publisher {
        .init(Result { try sequence.allSatisfy(predicate) })
    }

    public func collect() -> Result<[Publishers.Sequence<Elements, Failure>.Output], Failure>.Publisher {
        .init(.success(Array(sequence)))
    }

    public func compactMap<T>(_ transform: (Publishers.Sequence<Elements, Failure>.Output) -> T?) -> Publishers.Sequence<[T], Failure> {
        .init(sequence: sequence.compactMap(transform))
    }

    public func contains(where predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Result<Bool, Failure>.Publisher {
        .init(.success(sequence.contains(where: predicate)))
    }

    public func tryContains(where predicate: (Publishers.Sequence<Elements, Failure>.Output) throws -> Bool) -> Result<Bool, any Error>.Publisher {
        .init(Result { try sequence.contains(where: predicate) })
    }

    public func drop(while predicate: (Elements.Element) -> Bool) -> Publishers.Sequence<DropWhileSequence<Elements>, Failure> {
        .init(sequence: sequence.drop(while: predicate))
    }

    public func dropFirst(_ count: Int = 1) -> Publishers.Sequence<DropFirstSequence<Elements>, Failure> {
        .init(sequence: sequence.dropFirst(count))
    }

    public func filter(_ isIncluded: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        .init(sequence: sequence.filter(isIncluded))
    }

    public func ignoreOutput() -> Empty<Publishers.Sequence<Elements, Failure>.Output, Failure> {
        Empty()
    }

    public func map<T>(_ transform: (Elements.Element) -> T) -> Publishers.Sequence<[T], Failure> {
        .init(sequence: sequence.map(transform))
    }

    public func prefix(_ maxLength: Int) -> Publishers.Sequence<PrefixSequence<Elements>, Failure> {
        .init(sequence: sequence.prefix(maxLength))
    }

    public func prefix(while predicate: (Elements.Element) -> Bool) -> Publishers.Sequence<[Elements.Element], Failure> {
        .init(sequence: sequence.prefix(while: predicate))
    }

    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Publishers.Sequence<Elements, Failure>.Output) -> T) -> Result<T, Failure>.Publisher {
        .init(.success(sequence.reduce(initialResult, nextPartialResult)))
    }

    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Publishers.Sequence<Elements, Failure>.Output) throws -> T) -> Result<T, any Error>.Publisher {
        .init(Result { try sequence.reduce(initialResult, nextPartialResult) })
    }

    public func replaceNil<T>(with output: T) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> where Elements.Element == T? {
        .init(sequence: sequence.map { Optional($0 ?? output) })
    }

    public func scan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Publishers.Sequence<Elements, Failure>.Output) -> T) -> Publishers.Sequence<[T], Failure> {
        var partial = initialResult
        return .init(sequence: sequence.map { element in
            partial = nextPartialResult(partial, element)
            return partial
        })
    }

    public func setFailureType<E>(to error: E.Type) -> Publishers.Sequence<Elements, E> where E: Error {
        .init(sequence: sequence)
    }
}

extension Publishers.Sequence where Elements.Element: Equatable {
    public func removeDuplicates() -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        var kept: [Elements.Element] = []
        for element in sequence where kept.last != element {
            kept.append(element)
        }
        return .init(sequence: kept)
    }

    public func contains(_ output: Elements.Element) -> Result<Bool, Failure>.Publisher {
        .init(.success(sequence.contains(output)))
    }
}

extension Publishers.Sequence where Failure == Never {
    public func first(where predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        .init(sequence.first(where: predicate))
    }

    public func max(by areInIncreasingOrder: (Publishers.Sequence<Elements, Failure>.Output, Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        .init(sequence.max(by: areInIncreasingOrder))
    }

    public func min(by areInIncreasingOrder: (Publishers.Sequence<Elements, Failure>.Output, Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        .init(sequence.min(by: areInIncreasingOrder))
    }
}

extension Publishers.Sequence where Failure == Never, Elements.Element: Comparable {
    public func max() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        .init(sequence.max())
    }

    public func min() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        .init(sequence.min())
    }
}

extension Publishers.Sequence where Elements: Collection {
    public func count() -> Result<Int, Failure>.Publisher {
        .init(.success(sequence.count))
    }

    public func output(in range: Range<Elements.Index>) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        .init(sequence: Array(sequence[range]))
    }
}

extension Publishers.Sequence where Elements: Collection, Failure == Never {
    public func first() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        .init(sequence.first)
    }

    public func output(at index: Elements.Index) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        .init(sequence.startIndex <= index && index < sequence.endIndex ? sequence[index] : nil)
    }
}

extension Publishers.Sequence where Elements: BidirectionalCollection, Failure == Never {
    public func last() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        .init(sequence.last)
    }

    public func last(where predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        .init(sequence.last(where: predicate))
    }
}

extension Publishers.Sequence where Elements: RandomAccessCollection {
    public func count() -> Result<Int, Failure>.Publisher {
        .init(.success(sequence.count))
    }

    public func output(in range: Range<Elements.Index>) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        .init(sequence: Array(sequence[range]))
    }
}

extension Publishers.Sequence where Elements: RandomAccessCollection, Failure == Never {
    public func count() -> Just<Int> {
        Just(sequence.count)
    }

    public func output(at index: Elements.Index) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        .init(sequence.startIndex <= index && index < sequence.endIndex ? sequence[index] : nil)
    }
}

extension Publishers.Sequence where Elements: RangeReplaceableCollection {
    public func prepend(_ elements: Publishers.Sequence<Elements, Failure>.Output...) -> Publishers.Sequence<Elements, Failure> {
        prepend(elements)
    }

    public func prepend<S>(_ elements: S) -> Publishers.Sequence<Elements, Failure> where S: Swift.Sequence, Elements.Element == S.Element {
        var combined = Elements()
        combined.append(contentsOf: elements)
        combined.append(contentsOf: sequence)
        return .init(sequence: combined)
    }

    public func prepend(_ publisher: Publishers.Sequence<Elements, Failure>) -> Publishers.Sequence<Elements, Failure> {
        prepend(publisher.sequence)
    }

    public func append(_ elements: Publishers.Sequence<Elements, Failure>.Output...) -> Publishers.Sequence<Elements, Failure> {
        append(elements)
    }

    public func append<S>(_ elements: S) -> Publishers.Sequence<Elements, Failure> where S: Swift.Sequence, Elements.Element == S.Element {
        var combined = sequence
        combined.append(contentsOf: elements)
        return .init(sequence: combined)
    }

    public func append(_ publisher: Publishers.Sequence<Elements, Failure>) -> Publishers.Sequence<Elements, Failure> {
        append(publisher.sequence)
    }
}
