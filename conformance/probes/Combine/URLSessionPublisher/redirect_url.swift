// SPDX-License-Identifier: Apache-2.0
import Combine
import Foundation
import ProbeKit

// Spec memo P18.

private final class FixtureState: @unchecked Sendable {
    private let lock = NSLock()
    private var requests: [URLRequest] = []
    private var stopped = 0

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
    static let scheme = "nashi-publisher-redirect-url"

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == scheme
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.state.start(request)
        guard let url = request.url, let client else { return }
        if url.path == "/first" {
            let target = fixtureURL("/second")
            let redirect = HTTPURLResponse(url: url, statusCode: 302, httpVersion: "HTTP/1.1",
                                           headerFields: ["Location": target.absoluteString])!
            client.urlProtocol(self, wasRedirectedTo: URLRequest(url: target), redirectResponse: redirect)
            return
        }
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
    private var valueCount = 0

    func appendValue() -> String {
        lock.lock()
        defer { lock.unlock() }
        let prefix = "value" + String(valueCount) + "."
        valueCount += 1
        events.append("value")
        return prefix
    }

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

func probe_Combine_URLSessionPublisher_redirect_url(_ r: Recorder) {
    let session = URLSession(configuration: fixtureConfiguration())
    defer { session.invalidateAndCancel() }
    let log = EventLog()
    let publisher = session.dataTaskPublisher(for: fixtureURL("/first"))
    let token = publisher.sink { completion in
        recordCompletion(completion, in: log)
    } receiveValue: { output in
        let prefix = log.appendValue()
        r.record(prefix + "responseURL", output.response.url?.absoluteString)
    }
    ProbeRunLoop.run(until: { log.snapshot().ended }, timeout: 0.55)
    withExtendedLifetime(token) {}
    r.record("events", log.snapshot().events)
}
