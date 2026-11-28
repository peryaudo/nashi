// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that republishes its upstream and stops the process with a fatal error when the upstream fails.
    public struct AssertNoFailure<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Never

        public let upstream: Upstream

        public let prefix: String

        public let file: StaticString

        public let line: UInt

        public init(upstream: Upstream, prefix: String, file: StaticString, line: UInt) {
            self.upstream = upstream
            self.prefix = prefix
            self.file = file
            self.line = line
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, S.Failure == Never {
            upstream.subscribe(AssertNoFailureSubscriber<Upstream.Failure, S>(downstream: subscriber, prefix: prefix, file: file, line: line))
        }
    }
}

extension Publisher {
    /// Republishes this publisher and stops the process with a fatal error when it fails.
    ///
    /// The default `file` is `#filePath`; the oracle shows only that it is not the `#file` text.
    public func assertNoFailure(_ prefix: String = "", file: StaticString = #filePath, line: UInt = #line) -> Publishers.AssertNoFailure<Self> {
        Publishers.AssertNoFailure(upstream: self, prefix: prefix, file: file, line: line)
    }
}

/// What `assertNoFailure` subscribes to its upstream: it hands the upstream's subscription, its
/// elements, and its normal ends to the downstream unchanged, and raises a fatal error at a
/// failure.
struct AssertNoFailureSubscriber<UpstreamFailure, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where UpstreamFailure: Error, Downstream: Subscriber, Downstream.Failure == Never {
    typealias Input = Downstream.Input
    typealias Failure = UpstreamFailure

    let combineIdentifier = CombineIdentifier()
    let downstream: Downstream
    let prefix: String
    let file: StaticString
    let line: UInt

    func receive(subscription: any Subscription) {
        downstream.receive(subscription: subscription)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        downstream.receive(input)
    }

    func receive(completion: Subscribers.Completion<UpstreamFailure>) {
        switch completion {
        case .finished:
            downstream.receive(completion: .finished)
        case .failure(let failure):
            fatalError("\(prefix)\(failure)", file: file, line: line)
        }
    }

    var description: String {
        "AssertNoFailure"
    }

    var customMirror: Mirror {
        Mirror(self, children: ["file": file, "line": line, "prefix": prefix])
    }

    var playgroundDescription: Any {
        description
    }
}
