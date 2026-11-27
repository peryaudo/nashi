// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Result {
    /// A publisher of this result: its value, or its failure.
    public var publisher: Result<Success, Failure>.Publisher {
        nashiUnimplemented("Result.publisher")
    }

    /// The publisher of a result.
    public struct Publisher: Combine.Publisher {
        public typealias Output = Success

        public let result: Result<Result<Success, Failure>.Publisher.Output, Failure>

        public init(_ result: Result<Result<Success, Failure>.Publisher.Output, Failure>) {
            nashiUnimplemented("Result.Publisher.init(_:)")
        }

        public init(_ output: Result<Success, Failure>.Publisher.Output) {
            nashiUnimplemented("Result.Publisher.init(_:)")
        }

        public init(_ failure: Failure) {
            nashiUnimplemented("Result.Publisher.init(_:)")
        }

        public func receive<S>(subscriber: S) where Success == S.Input, Failure == S.Failure, S: Subscriber {
            nashiUnimplemented("Result.Publisher.receive(subscriber:)")
        }
    }
}

extension Result.Publisher: Equatable where Success: Equatable, Failure: Equatable {
    public static func == (lhs: Result<Success, Failure>.Publisher, rhs: Result<Success, Failure>.Publisher) -> Bool {
        nashiUnimplemented("Result.Publisher.==(_:_:)")
    }
}

extension Result.Publisher where Success: Equatable {
    public func contains(_ output: Result<Success, Failure>.Publisher.Output) -> Result<Bool, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.contains(_:)")
    }

    public func removeDuplicates() -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.removeDuplicates()")
    }
}

extension Result.Publisher where Success: Comparable {
    public func min() -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.min()")
    }

    public func max() -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.max()")
    }
}

extension Result.Publisher where Failure == Never {
    public func setFailureType<E>(to failureType: E.Type) -> Result<Result<Success, Failure>.Publisher.Output, E>.Publisher where E: Error {
        nashiUnimplemented("Result.Publisher.setFailureType(to:)")
    }
}

extension Result.Publisher {
    public func allSatisfy(_ predicate: (Result<Success, Failure>.Publisher.Output) -> Bool) -> Result<Bool, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.allSatisfy(_:)")
    }

    public func tryAllSatisfy(_ predicate: (Result<Success, Failure>.Publisher.Output) throws -> Bool) -> Result<Bool, any Error>.Publisher {
        nashiUnimplemented("Result.Publisher.tryAllSatisfy(_:)")
    }

    public func collect() -> Result<[Result<Success, Failure>.Publisher.Output], Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.collect()")
    }

    public func min(by areInIncreasingOrder: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.min(by:)")
    }

    public func tryMin(by areInIncreasingOrder: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) throws -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, any Error>.Publisher {
        nashiUnimplemented("Result.Publisher.tryMin(by:)")
    }

    public func max(by areInIncreasingOrder: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.max(by:)")
    }

    public func tryMax(by areInIncreasingOrder: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) throws -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, any Error>.Publisher {
        nashiUnimplemented("Result.Publisher.tryMax(by:)")
    }

    public func contains(where predicate: (Result<Success, Failure>.Publisher.Output) -> Bool) -> Result<Bool, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.contains(where:)")
    }

    public func tryContains(where predicate: (Result<Success, Failure>.Publisher.Output) throws -> Bool) -> Result<Bool, any Error>.Publisher {
        nashiUnimplemented("Result.Publisher.tryContains(where:)")
    }

    public func count() -> Result<Int, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.count()")
    }

    public func first() -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.first()")
    }

    public func last() -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.last()")
    }

    public func ignoreOutput() -> Empty<Result<Success, Failure>.Publisher.Output, Failure> {
        nashiUnimplemented("Result.Publisher.ignoreOutput()")
    }

    public func map<T>(_ transform: (Result<Success, Failure>.Publisher.Output) -> T) -> Result<T, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.map(_:)")
    }

    public func tryMap<T>(_ transform: (Result<Success, Failure>.Publisher.Output) throws -> T) -> Result<T, any Error>.Publisher {
        nashiUnimplemented("Result.Publisher.tryMap(_:)")
    }

    public func mapError<E>(_ transform: (Failure) -> E) -> Result<Result<Success, Failure>.Publisher.Output, E>.Publisher where E: Error {
        nashiUnimplemented("Result.Publisher.mapError(_:)")
    }

    public func reduce<T>(_ initialResult: T, _ nextPartialResult: (T, Result<Success, Failure>.Publisher.Output) -> T) -> Result<T, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.reduce(_:_:)")
    }

    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: (T, Result<Success, Failure>.Publisher.Output) throws -> T) -> Result<T, any Error>.Publisher {
        nashiUnimplemented("Result.Publisher.tryReduce(_:_:)")
    }

    public func removeDuplicates(by predicate: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.removeDuplicates(by:)")
    }

    public func tryRemoveDuplicates(by predicate: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) throws -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, any Error>.Publisher {
        nashiUnimplemented("Result.Publisher.tryRemoveDuplicates(by:)")
    }

    public func replaceError(with output: Result<Success, Failure>.Publisher.Output) -> Result<Result<Success, Failure>.Publisher.Output, Never>.Publisher {
        nashiUnimplemented("Result.Publisher.replaceError(with:)")
    }

    public func replaceEmpty(with output: Result<Success, Failure>.Publisher.Output) -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.replaceEmpty(with:)")
    }

    public func retry(_ times: Int) -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.retry(_:)")
    }

    public func scan<T>(_ initialResult: T, _ nextPartialResult: (T, Result<Success, Failure>.Publisher.Output) -> T) -> Result<T, Failure>.Publisher {
        nashiUnimplemented("Result.Publisher.scan(_:_:)")
    }

    public func tryScan<T>(_ initialResult: T, _ nextPartialResult: (T, Result<Success, Failure>.Publisher.Output) throws -> T) -> Result<T, any Error>.Publisher {
        nashiUnimplemented("Result.Publisher.tryScan(_:_:)")
    }
}
