// SPDX-License-Identifier: Apache-2.0
// URLSession.dataTaskPublisher(for:) and URLSession.DataTaskPublisher, from
// https://developer.apple.com/documentation/foundation/urlsession/datataskpublisher and the pages of
// its members (docs/spec/Combine/URLSessionPublisher.md).

import Combine
import FoundationEssentials
import ObjectiveC

extension URLSession {
    public func dataTaskPublisher(for url: URL) -> URLSession.DataTaskPublisher {
        dataTaskPublisher(for: URLRequest(url: url))
    }

    public func dataTaskPublisher(for request: URLRequest) -> URLSession.DataTaskPublisher {
        DataTaskPublisher(request: request, session: self)
    }

    public struct DataTaskPublisher: Publisher, Sendable {
        public typealias Output = (data: Data, response: URLResponse)
        public typealias Failure = URLError

        public let request: URLRequest
        public let session: URLSession

        public init(request: URLRequest, session: URLSession) {
            self.request = request
            self.session = session
        }

        public func receive<S: Subscriber>(subscriber: S)
        where S.Input == Output, S.Failure == Failure {
            subscriber.receive(subscription: DataTaskSubscription(parent: self, downstream: subscriber))
        }
    }
}

// The demand and completion rules follow the Foundation overlay and the oracle observations
// in docs/spec/Combine/URLSessionPublisher.md.
private final class DataTaskSubscription<Downstream: Subscriber>: Subscription,
    CustomStringConvertible, CustomReflectable, @unchecked Sendable
where Downstream.Input == URLSession.DataTaskPublisher.Output, Downstream.Failure == URLError {
    private let lock = NSLock()
    private var task: URLSessionDataTask?
    private var downstream: Downstream?
    private var parent: URLSession.DataTaskPublisher?
    private var demand: Subscribers.Demand = .none

    init(parent: URLSession.DataTaskPublisher, downstream: Downstream) {
        self.parent = parent
        self.downstream = downstream
    }

    var description: String { "DataTaskPublisher" }

    var customMirror: Mirror {
        lock.withLock {
            Mirror(self, children: [
                "task": task as Any, "downstream": downstream as Any,
                "parent": parent as Any, "demand": demand
            ])
        }
    }

    func request(_ amount: Subscribers.Demand) {
        let (newParent, existingTask) = lock.withLock {
            () -> (URLSession.DataTaskPublisher?, URLSessionDataTask?) in
            guard let parent else { return (nil, nil) }
            precondition(amount > .none, "Demand must be positive")
            let firstRequest = demand == .none
            demand += amount
            return (firstRequest ? parent : nil, task)
        }
        if let newParent {
            let newTask = newParent.session.dataTask(with: newParent.request) { data, response, error in
                self.complete(data: data, response: response, error: error)
            }
            let active = lock.withLock {
                guard parent != nil else { return false }
                task = newTask
                return true
            }
            if active {
                newTask.resume()
            } else {
                newTask.cancel()
            }
        } else {
            existingTask?.resume()
        }
    }

    func cancel() {
        let (task, downstream, parent) = disconnect(requiresDemand: false)
        task?.cancel()
        withExtendedLifetime((downstream, parent)) {}
    }

    private func complete(data: Data?, response: URLResponse?, error: (any Error)?) {
        let (task, downstream, parent) = disconnect(requiresDemand: true)
        guard let downstream else { return }
        defer { withExtendedLifetime((task, parent)) {} }
        if error == nil, let response {
            _ = downstream.receive((data ?? Data(), response))
            downstream.receive(completion: .finished)
        } else if let error = error as? URLError {
            downstream.receive(completion: .failure(error))
        } else if let error = error as? NSError, error.domain == NSURLErrorDomain {
            let failure = URLError(.init(rawValue: error.code), userInfo: error.userInfo)
            downstream.receive(completion: .failure(failure))
        } else {
            downstream.receive(completion: .failure(URLError(.unknown)))
        }
    }

    private func disconnect(requiresDemand: Bool)
        -> (URLSessionDataTask?, Downstream?, URLSession.DataTaskPublisher?) {
        lock.withLock {
            if requiresDemand && demand == .none { return (nil, nil, nil) }
            let released = (task, downstream, parent)
            task = nil
            downstream = nil
            parent = nil
            demand = .none
            return released
        }
    }
}
