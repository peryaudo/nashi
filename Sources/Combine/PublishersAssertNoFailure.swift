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
            let prefix = self.prefix
            let file = self.file
            let line = self.line
            upstream.subscribe(ForwardingSubscriber<Upstream.Output, Upstream.Failure, S>(name: "AssertNoFailure", downstream: subscriber, children: [("file", file), ("line", line), ("prefix", prefix)], value: { $0 }, failure: { error in
                fatalError("\(prefix)\(error)", file: file, line: line)
            }))
        }
    }
}

extension Publisher {
    /// Republishes this publisher and stops the process with a fatal error when it fails.
    public func assertNoFailure(_ prefix: String = "", file: StaticString = #filePath, line: UInt = #line) -> Publishers.AssertNoFailure<Self> {
        Publishers.AssertNoFailure(upstream: self, prefix: prefix, file: file, line: line)
    }
}
