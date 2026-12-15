// SPDX-License-Identifier: Apache-2.0
// URLSession.dataTaskPublisher(for:) and URLSession.DataTaskPublisher, from
// https://developer.apple.com/documentation/foundation/urlsession/datataskpublisher and the pages of
// its members (docs/spec/Combine/URLSessionPublisher.md).

import Combine
import FoundationEssentials
internal import NashiRuntime

extension URLSession {
    public func dataTaskPublisher(for url: URL) -> URLSession.DataTaskPublisher {
        nashiUnimplemented("URLSession.dataTaskPublisher(for:)")
    }

    public func dataTaskPublisher(for request: URLRequest) -> URLSession.DataTaskPublisher {
        nashiUnimplemented("URLSession.dataTaskPublisher(for:)")
    }

    public struct DataTaskPublisher: Publisher, Sendable {
        public typealias Output = (data: Data, response: URLResponse)
        public typealias Failure = URLError

        public var request: URLRequest {
            nashiUnimplemented("URLSession.DataTaskPublisher.request")
        }

        public var session: URLSession {
            nashiUnimplemented("URLSession.DataTaskPublisher.session")
        }

        public init(request: URLRequest, session: URLSession) {
            nashiUnimplemented("URLSession.DataTaskPublisher.init(request:session:)")
        }

        public func receive<S: Subscriber>(subscriber: S)
        where S.Input == Output, S.Failure == Failure {
            nashiUnimplemented("URLSession.DataTaskPublisher.receive(subscriber:)")
        }
    }
}
