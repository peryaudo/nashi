// SPDX-License-Identifier: Apache-2.0
import Combine
import Foundation
import ProbeKit

// Spec memo D3 and P15.

private func requestBody(_ request: URLRequest) -> [UInt8]? {
    if let data = request.httpBody { return Array(data) }
    guard let stream = request.httpBodyStream else { return nil }
    stream.open()
    defer { stream.close() }

    var body: [UInt8] = []
    var buffer = [UInt8](repeating: 0, count: 16)
    for _ in 0..<4 {
        let count = stream.read(&buffer, maxLength: 16)
        if count < 0 { return nil }
        if count == 0 { return body }
        body.append(contentsOf: buffer.prefix(count))
    }
    return body
}

private final class FixtureState: @unchecked Sendable {
    private let lock = NSLock()
    private var requests: [URLRequest] = []
    private var stopped = 0
    private var receivedBody: [UInt8]?

    func start(_ request: URLRequest) {
        let body = requestBody(request)
        lock.lock()
        requests.append(request)
        receivedBody = body
        lock.unlock()
    }

    func stop() {
        lock.lock()
        stopped += 1
        lock.unlock()
    }

    func snapshot() -> (requests: [URLRequest], stops: Int, body: [UInt8]?) {
        lock.lock()
        defer { lock.unlock() }
        return (requests, stopped, receivedBody)
    }
}

private final class FixtureProtocol: URLProtocol, @unchecked Sendable {
    static let state = FixtureState()
    static let scheme = "nashi-publisher-direct-initializer"

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == scheme
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.state.start(request)
        guard let url = request.url, let client else { return }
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

func probe_Combine_URLSessionPublisher_direct_initializer(_ r: Recorder) {
    let session = URLSession(configuration: fixtureConfiguration())
    defer { session.invalidateAndCancel() }

    var request = URLRequest(url: fixtureURL("/submit"), timeoutInterval: 5)
    request.httpMethod = "PUT"
    request.setValue("probe", forHTTPHeaderField: "X-Fixture-Input")
    request.httpBody = Data([5, 6])
    let log = EventLog()
    let publisher = URLSession.DataTaskPublisher(request: request, session: session)
    let token = publisher.sink { completion in
        recordCompletion(completion, in: log)
    } receiveValue: { _ in
        log.append("value")
    }
    ProbeRunLoop.run(until: { log.snapshot().ended }, timeout: 0.55)
    withExtendedLifetime(token) {}
    r.record("events", log.snapshot().events)

    r.record("sameRequest", publisher.request == request)
    r.record("sameSession", publisher.session === session)
    let received = FixtureProtocol.state.snapshot().requests.first
    r.record("method", received?.httpMethod)
    r.record("header", received?.value(forHTTPHeaderField: "X-Fixture-Input"))
    r.record("body", FixtureProtocol.state.snapshot().body)
}
