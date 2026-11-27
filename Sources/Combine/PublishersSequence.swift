// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher of the elements of a sequence.
    public struct Sequence<Elements, Failure>: Publisher where Elements: Swift.Sequence, Failure: Error {
        public typealias Output = Elements.Element

        public let sequence: Elements

        public init(sequence: Elements) {
            nashiUnimplemented("Publishers.Sequence.init(sequence:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Elements.Element == S.Input {
            nashiUnimplemented("Publishers.Sequence.receive(subscriber:)")
        }
    }
}

extension Publishers.Sequence: Equatable where Elements: Equatable {
    public static func == (lhs: Publishers.Sequence<Elements, Failure>, rhs: Publishers.Sequence<Elements, Failure>) -> Bool {
        nashiUnimplemented("Publishers.Sequence.==(_:_:)")
    }
}

extension Sequence {
    /// A publisher of the elements of this sequence.
    public var publisher: Publishers.Sequence<Self, Never> {
        nashiUnimplemented("Sequence.publisher")
    }
}

extension Publishers.Sequence {
    public func allSatisfy(_ predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Result<Bool, Failure>.Publisher {
        nashiUnimplemented("Publishers.Sequence.allSatisfy(_:)")
    }

    public func tryAllSatisfy(_ predicate: (Publishers.Sequence<Elements, Failure>.Output) throws -> Bool) -> Result<Bool, any Error>.Publisher {
        nashiUnimplemented("Publishers.Sequence.tryAllSatisfy(_:)")
    }

    public func collect() -> Result<[Publishers.Sequence<Elements, Failure>.Output], Failure>.Publisher {
        nashiUnimplemented("Publishers.Sequence.collect()")
    }

    public func compactMap<T>(_ transform: (Publishers.Sequence<Elements, Failure>.Output) -> T?) -> Publishers.Sequence<[T], Failure> {
        nashiUnimplemented("Publishers.Sequence.compactMap(_:)")
    }

    public func contains(where predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Result<Bool, Failure>.Publisher {
        nashiUnimplemented("Publishers.Sequence.contains(where:)")
    }

    public func tryContains(where predicate: (Publishers.Sequence<Elements, Failure>.Output) throws -> Bool) -> Result<Bool, any Error>.Publisher {
        nashiUnimplemented("Publishers.Sequence.tryContains(where:)")
    }

    public func drop(while predicate: (Elements.Element) -> Bool) -> Publishers.Sequence<DropWhileSequence<Elements>, Failure> {
        nashiUnimplemented("Publishers.Sequence.drop(while:)")
    }

    public func dropFirst(_ count: Int = 1) -> Publishers.Sequence<DropFirstSequence<Elements>, Failure> {
        nashiUnimplemented("Publishers.Sequence.dropFirst(_:)")
    }

    public func filter(_ isIncluded: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        nashiUnimplemented("Publishers.Sequence.filter(_:)")
    }

    public func ignoreOutput() -> Empty<Publishers.Sequence<Elements, Failure>.Output, Failure> {
        nashiUnimplemented("Publishers.Sequence.ignoreOutput()")
    }

    public func map<T>(_ transform: (Elements.Element) -> T) -> Publishers.Sequence<[T], Failure> {
        nashiUnimplemented("Publishers.Sequence.map(_:)")
    }

    public func prefix(_ maxLength: Int) -> Publishers.Sequence<PrefixSequence<Elements>, Failure> {
        nashiUnimplemented("Publishers.Sequence.prefix(_:)")
    }

    public func prefix(while predicate: (Elements.Element) -> Bool) -> Publishers.Sequence<[Elements.Element], Failure> {
        nashiUnimplemented("Publishers.Sequence.prefix(while:)")
    }

    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Publishers.Sequence<Elements, Failure>.Output) -> T) -> Result<T, Failure>.Publisher {
        nashiUnimplemented("Publishers.Sequence.reduce(_:_:)")
    }

    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Publishers.Sequence<Elements, Failure>.Output) throws -> T) -> Result<T, any Error>.Publisher {
        nashiUnimplemented("Publishers.Sequence.tryReduce(_:_:)")
    }

    public func replaceNil<T>(with output: T) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> where Elements.Element == T? {
        nashiUnimplemented("Publishers.Sequence.replaceNil(with:)")
    }

    public func scan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Publishers.Sequence<Elements, Failure>.Output) -> T) -> Publishers.Sequence<[T], Failure> {
        nashiUnimplemented("Publishers.Sequence.scan(_:_:)")
    }

    public func setFailureType<E>(to error: E.Type) -> Publishers.Sequence<Elements, E> where E: Error {
        nashiUnimplemented("Publishers.Sequence.setFailureType(to:)")
    }
}

extension Publishers.Sequence where Elements.Element: Equatable {
    public func removeDuplicates() -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        nashiUnimplemented("Publishers.Sequence.removeDuplicates()")
    }

    public func contains(_ output: Elements.Element) -> Result<Bool, Failure>.Publisher {
        nashiUnimplemented("Publishers.Sequence.contains(_:)")
    }
}

extension Publishers.Sequence where Failure == Never {
    public func first(where predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        nashiUnimplemented("Publishers.Sequence.first(where:)")
    }

    public func max(by areInIncreasingOrder: (Publishers.Sequence<Elements, Failure>.Output, Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        nashiUnimplemented("Publishers.Sequence.max(by:)")
    }

    public func min(by areInIncreasingOrder: (Publishers.Sequence<Elements, Failure>.Output, Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        nashiUnimplemented("Publishers.Sequence.min(by:)")
    }
}

extension Publishers.Sequence where Failure == Never, Elements.Element: Comparable {
    public func max() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        nashiUnimplemented("Publishers.Sequence.max()")
    }

    public func min() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        nashiUnimplemented("Publishers.Sequence.min()")
    }
}

extension Publishers.Sequence where Elements: Collection {
    public func count() -> Result<Int, Failure>.Publisher {
        nashiUnimplemented("Publishers.Sequence.count()")
    }

    public func output(in range: Range<Elements.Index>) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        nashiUnimplemented("Publishers.Sequence.output(in:)")
    }
}

extension Publishers.Sequence where Elements: Collection, Failure == Never {
    public func first() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        nashiUnimplemented("Publishers.Sequence.first()")
    }

    public func output(at index: Elements.Index) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        nashiUnimplemented("Publishers.Sequence.output(at:)")
    }
}

extension Publishers.Sequence where Elements: BidirectionalCollection, Failure == Never {
    public func last() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        nashiUnimplemented("Publishers.Sequence.last()")
    }

    public func last(where predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        nashiUnimplemented("Publishers.Sequence.last(where:)")
    }
}

extension Publishers.Sequence where Elements: RandomAccessCollection {
    public func count() -> Result<Int, Failure>.Publisher {
        nashiUnimplemented("Publishers.Sequence.count()")
    }

    public func output(in range: Range<Elements.Index>) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        nashiUnimplemented("Publishers.Sequence.output(in:)")
    }
}

extension Publishers.Sequence where Elements: RandomAccessCollection, Failure == Never {
    public func count() -> Just<Int> {
        nashiUnimplemented("Publishers.Sequence.count()")
    }

    public func output(at index: Elements.Index) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        nashiUnimplemented("Publishers.Sequence.output(at:)")
    }
}

extension Publishers.Sequence where Elements: RangeReplaceableCollection {
    public func prepend(_ elements: Publishers.Sequence<Elements, Failure>.Output...) -> Publishers.Sequence<Elements, Failure> {
        nashiUnimplemented("Publishers.Sequence.prepend(_:)")
    }

    public func prepend<S>(_ elements: S) -> Publishers.Sequence<Elements, Failure> where S: Swift.Sequence, Elements.Element == S.Element {
        nashiUnimplemented("Publishers.Sequence.prepend(_:)")
    }

    public func prepend(_ publisher: Publishers.Sequence<Elements, Failure>) -> Publishers.Sequence<Elements, Failure> {
        nashiUnimplemented("Publishers.Sequence.prepend(_:)")
    }

    public func append(_ elements: Publishers.Sequence<Elements, Failure>.Output...) -> Publishers.Sequence<Elements, Failure> {
        nashiUnimplemented("Publishers.Sequence.append(_:)")
    }

    public func append<S>(_ elements: S) -> Publishers.Sequence<Elements, Failure> where S: Swift.Sequence, Elements.Element == S.Element {
        nashiUnimplemented("Publishers.Sequence.append(_:)")
    }

    public func append(_ publisher: Publishers.Sequence<Elements, Failure>) -> Publishers.Sequence<Elements, Failure> {
        nashiUnimplemented("Publishers.Sequence.append(_:)")
    }
}
