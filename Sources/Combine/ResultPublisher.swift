// SPDX-License-Identifier: Apache-2.0

extension Result {
    /// A publisher of this result: its value, or its failure.
    public var publisher: Result<Success, Failure>.Publisher {
        Result<Success, Failure>.Publisher(self)
    }

    /// The publisher of a result.
    public struct Publisher: Combine.Publisher {
        public typealias Output = Success

        public let result: Result<Result<Success, Failure>.Publisher.Output, Failure>

        public init(_ result: Result<Result<Success, Failure>.Publisher.Output, Failure>) {
            self.result = result
        }

        public init(_ output: Result<Success, Failure>.Publisher.Output) {
            self.result = .success(output)
        }

        public init(_ failure: Failure) {
            self.result = .failure(failure)
        }

        public func receive<S>(subscriber: S) where Success == S.Input, Failure == S.Failure, S: Subscriber {
            switch result {
            case .success(let output):
                subscriber.receive(subscription: OnceSubscription(value: output, downstream: subscriber, name: "Once"))
            case .failure(let failure):
                subscriber.receive(subscription: Subscriptions.empty)
                subscriber.receive(completion: .failure(failure))
            }
        }
    }
}

extension Result.Publisher: Equatable where Success: Equatable, Failure: Equatable {
    public static func == (lhs: Result<Success, Failure>.Publisher, rhs: Result<Success, Failure>.Publisher) -> Bool {
        lhs.result == rhs.result
    }
}

extension Result.Publisher where Success: Equatable {
    public func contains(_ output: Result<Success, Failure>.Publisher.Output) -> Result<Bool, Failure>.Publisher {
        .init(result.map { $0 == output })
    }

    public func removeDuplicates() -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        self
    }
}

extension Result.Publisher where Success: Comparable {
    public func min() -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        self
    }

    public func max() -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        self
    }
}

extension Result.Publisher where Failure == Never {
    public func setFailureType<E>(to failureType: E.Type) -> Result<Result<Success, Failure>.Publisher.Output, E>.Publisher where E: Error {
        switch result {
        case .success(let output):
            return .init(.success(output))
        }
    }
}

extension Result.Publisher {
    public func allSatisfy(_ predicate: (Result<Success, Failure>.Publisher.Output) -> Bool) -> Result<Bool, Failure>.Publisher {
        .init(result.map(predicate))
    }

    public func tryAllSatisfy(_ predicate: (Result<Success, Failure>.Publisher.Output) throws -> Bool) -> Result<Bool, any Error>.Publisher {
        .init(tryMapResult(predicate))
    }

    public func collect() -> Result<[Result<Success, Failure>.Publisher.Output], Failure>.Publisher {
        .init(result.map { [$0] })
    }

    public func min(by areInIncreasingOrder: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        self
    }

    public func tryMin(by areInIncreasingOrder: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) throws -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, any Error>.Publisher {
        .init(tryMapResult { output in
            _ = try areInIncreasingOrder(output, output)
            return output
        })
    }

    public func max(by areInIncreasingOrder: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        self
    }

    public func tryMax(by areInIncreasingOrder: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) throws -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, any Error>.Publisher {
        .init(tryMapResult { output in
            _ = try areInIncreasingOrder(output, output)
            return output
        })
    }

    public func contains(where predicate: (Result<Success, Failure>.Publisher.Output) -> Bool) -> Result<Bool, Failure>.Publisher {
        .init(result.map(predicate))
    }

    public func tryContains(where predicate: (Result<Success, Failure>.Publisher.Output) throws -> Bool) -> Result<Bool, any Error>.Publisher {
        .init(tryMapResult(predicate))
    }

    public func count() -> Result<Int, Failure>.Publisher {
        .init(result.map { _ in 1 })
    }

    public func first() -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        self
    }

    public func last() -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        self
    }

    public func ignoreOutput() -> Empty<Result<Success, Failure>.Publisher.Output, Failure> {
        Empty()
    }

    public func map<T>(_ transform: (Result<Success, Failure>.Publisher.Output) -> T) -> Result<T, Failure>.Publisher {
        .init(result.map(transform))
    }

    public func tryMap<T>(_ transform: (Result<Success, Failure>.Publisher.Output) throws -> T) -> Result<T, any Error>.Publisher {
        .init(tryMapResult(transform))
    }

    public func mapError<E>(_ transform: (Failure) -> E) -> Result<Result<Success, Failure>.Publisher.Output, E>.Publisher where E: Error {
        .init(result.mapError(transform))
    }

    public func reduce<T>(_ initialResult: T, _ nextPartialResult: (T, Result<Success, Failure>.Publisher.Output) -> T) -> Result<T, Failure>.Publisher {
        .init(result.map { nextPartialResult(initialResult, $0) })
    }

    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: (T, Result<Success, Failure>.Publisher.Output) throws -> T) -> Result<T, any Error>.Publisher {
        .init(tryMapResult { try nextPartialResult(initialResult, $0) })
    }

    public func removeDuplicates(by predicate: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        self
    }

    public func tryRemoveDuplicates(by predicate: (Result<Success, Failure>.Publisher.Output, Result<Success, Failure>.Publisher.Output) throws -> Bool) -> Result<Result<Success, Failure>.Publisher.Output, any Error>.Publisher {
        .init(tryMapResult { output in
            _ = try predicate(output, output)
            return output
        })
    }

    public func replaceError(with output: Result<Success, Failure>.Publisher.Output) -> Result<Result<Success, Failure>.Publisher.Output, Never>.Publisher {
        switch result {
        case .success(let value):
            return .init(.success(value))
        case .failure:
            return .init(.success(output))
        }
    }

    public func replaceEmpty(with output: Result<Success, Failure>.Publisher.Output) -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        self
    }

    public func retry(_ times: Int) -> Result<Result<Success, Failure>.Publisher.Output, Failure>.Publisher {
        self
    }

    public func scan<T>(_ initialResult: T, _ nextPartialResult: (T, Result<Success, Failure>.Publisher.Output) -> T) -> Result<T, Failure>.Publisher {
        .init(result.map { nextPartialResult(initialResult, $0) })
    }

    public func tryScan<T>(_ initialResult: T, _ nextPartialResult: (T, Result<Success, Failure>.Publisher.Output) throws -> T) -> Result<T, any Error>.Publisher {
        .init(tryMapResult { try nextPartialResult(initialResult, $0) })
    }
}

extension Result.Publisher {
    /// The success transformed by a closure that may throw, or the failure as `any Error`.
    private func tryMapResult<T>(_ transform: (Success) throws -> T) -> Result<T, any Error> {
        switch result {
        case .success(let output):
            return Result<T, any Error> { try transform(output) }
        case .failure(let failure):
            return .failure(failure)
        }
    }
}
