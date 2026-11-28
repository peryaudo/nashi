// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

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
            nashiUnimplemented("Publishers.AssertNoFailure.init(upstream:prefix:file:line:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, S.Failure == Never {
            nashiUnimplemented("Publishers.AssertNoFailure.receive(subscriber:)")
        }
    }
}

extension Publisher {
    /// Republishes this publisher and stops the process with a fatal error when it fails.
    public func assertNoFailure(_ prefix: String = "", file: StaticString = #file, line: UInt = #line) -> Publishers.AssertNoFailure<Self> {
        nashiUnimplemented("Publisher.assertNoFailure(_:file:line:)")
    }
}
