// SPDX-License-Identifier: Apache-2.0
import Combine
import Foundation
import ProbeKit

// Spec memo P21.

private final class FixtureState: @unchecked Sendable {
    private let lock = NSLock()
    private var requests: [URLRequest] = []
    private var stopped = 0

    private var ready = false

    func releaseResponse() {
        lock.lock()
        ready = true
        lock.unlock()
    }

    var canRespond: Bool {
        lock.lock()
        defer { lock.unlock() }
        return ready
    }

    func start(_ request: URLRequest) {
        lock.lock()
        requests.append(request)
        lock.unlock()
    }

    func stop() {
        lock.lock()
        stopped += 1
        lock.unlock()
    }

    func snapshot() -> (requests: [URLRequest], stops: Int) {
        lock.lock()
        defer { lock.unlock() }
        return (requests, stopped)
    }
}

private final class FixtureProtocol: URLProtocol, @unchecked Sendable {
    static let state = FixtureState()
    static let scheme = "nashi-publisher-task-state"

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == scheme
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.state.start(request)
        guard let url = request.url, let client else { return }
        guard ProbeRunLoop.run(until: { Self.state.canRespond }, timeout: 0.55) else { return }
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                       headerFields: ["X-Fixture": "publisher"])!
        client.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client.urlProtocol(self, didLoad: Data([2, 4, 6]))
        client.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {
        Self.state.stop()
    }
}

private func fixtureURL(_ path: String = "/payload") -> URL {
    URL(string: FixtureProtocol.scheme + "://fixture.invalid" + path)!
}

private func fixtureConfiguration() -> URLSessionConfiguration {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [FixtureProtocol.self]
    configuration.urlCache = nil
    return configuration
}

private final class EventLog: @unchecked Sendable {
    private let lock = NSLock()
    private var events: [String] = []
    private var ended = false

    func append(_ event: String, terminal: Bool = false) {
        lock.lock()
        events.append(event)
        ended = ended || terminal
        lock.unlock()
    }

    func snapshot() -> (events: [String], ended: Bool) {
        lock.lock()
        defer { lock.unlock() }
        return (events, ended)
    }
}

private func recordCompletion(_ completion: Subscribers.Completion<URLError>,
                              in log: EventLog) {
    switch completion {
    case .finished: log.append("finished", terminal: true)
    case .failure(let error): log.append("failure:" + String(error.code.rawValue), terminal: true)
    }
}

private final class ManualSubscriber: Subscriber {
    typealias Input = (data: Data, response: URLResponse)
    typealias Failure = URLError

    private(set) var subscription: (any Subscription)?
    let log = EventLog()

    func receive(subscription: any Subscription) {
        self.subscription = subscription
        log.append("subscription")
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        log.append("value")
        return .none
    }

    func receive(completion: Subscribers.Completion<URLError>) {
        recordCompletion(completion, in: log)
    }
}

private final class TaskSnapshot: @unchecked Sendable {
    private let lock = NSLock()
    private var tasks: [URLSessionTask]?

    func store(_ tasks: [URLSessionTask]) {
        lock.lock()
        self.tasks = tasks
        lock.unlock()
    }

    func read() -> [URLSessionTask]? {
        lock.lock()
        defer { lock.unlock() }
        return tasks
    }
}

private func allTasks(_ session: URLSession) -> [URLSessionTask]? {
    let snapshot = TaskSnapshot()
    session.getAllTasks { snapshot.store($0) }
    ProbeRunLoop.run(until: { snapshot.read() != nil }, timeout: 0.18)
    return snapshot.read()
}

func probe_Combine_URLSessionPublisher_task_state(_ r: Recorder) {
    let session = URLSession(configuration: fixtureConfiguration())
    defer { session.invalidateAndCancel() }
    let publisher = session.dataTaskPublisher(for: fixtureURL())
    let subscriber = ManualSubscriber()
    publisher.receive(subscriber: subscriber)
    defer { subscriber.subscription?.cancel() }

    subscriber.subscription?.request(.max(1))
    ProbeRunLoop.run(until: { !FixtureProtocol.state.snapshot().requests.isEmpty }, timeout: 0.16)
    let running = allTasks(session)
    r.record("runningCount", running?.count)
    r.record("runningState", running?.first?.state.rawValue)
    r.record("originalURL", running?.first?.originalRequest?.url?.absoluteString)
    FixtureProtocol.state.releaseResponse()
    ProbeRunLoop.run(until: { subscriber.log.snapshot().ended }, timeout: 0.32)
    r.record("afterCount", allTasks(session)?.count)
}
