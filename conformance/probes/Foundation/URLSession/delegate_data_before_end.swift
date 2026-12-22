// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class Feed_delegate_data_before_end: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)
    nonisolated(unsafe) static var current: Feed_delegate_data_before_end?

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-before-end"
    }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        Self.current = self
        Self.started.signal()
    }
    override func stopLoading() {}

    func respond(typed: Bool, length: Int?) {
        var headers: [String: String] = [:]
        if typed { headers["Content-Type"] = "application/octet-stream" }
        if let length { headers["Content-Length"] = String(length) }
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1",
                                       headerFields: headers)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
    }
    func send(_ count: Int) {
        client?.urlProtocol(self, didLoad: Data(repeating: 0x61, count: count))
    }
    func finish() { client?.urlProtocolDidFinishLoading(self) }
}

private final class Watch_delegate_data_before_end: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let delivered = DispatchSemaphore(value: 0)
    let completed = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var bytes = 0

    var received: Int {
        lock.lock()
        defer { lock.unlock() }
        return bytes
    }
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        lock.lock()
        bytes += data.count
        lock.unlock()
        delivered.signal()
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        completed.signal()
    }
}

func probe_Foundation_URLSession_delegate_data_before_end(_ r: Recorder) {
    let cases: [(label: String, typed: Bool, declared: Bool, size: Int)] = [
        ("typedByteDeclared", true, true, 1),
        ("typedByteUndeclared", true, false, 1),
        ("untypedBlockDeclared", false, true, 600),
        ("untypedBlockUndeclared", false, false, 600),
    ]
    for item in cases {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Feed_delegate_data_before_end.self]
        config.urlCache = nil
        let watch = Watch_delegate_data_before_end()
        let session = URLSession(configuration: config, delegate: watch, delegateQueue: nil)
        session.dataTask(with: URL(string: "nashi-before-end://fixture.invalid/item")!).resume()
        guard Feed_delegate_data_before_end.started.wait(timeout: .now() + .milliseconds(200)) == .success,
              let feed = Feed_delegate_data_before_end.current else {
            r.record(item.label + "Started", false)
            session.invalidateAndCancel()
            continue
        }
        feed.respond(typed: item.typed, length: item.declared ? item.size + 100 : nil)
        feed.send(item.size)
        r.record(item.label + "ArrivedBeforeEnd",
                 watch.delivered.wait(timeout: .now() + .milliseconds(120)) == .success)
        r.record(item.label + "BytesBeforeEnd", watch.received)
        feed.send(100)
        feed.finish()
        r.record(item.label + "Completed", watch.completed.wait(timeout: .now() + .milliseconds(150)) == .success)
        r.record(item.label + "BytesAtEnd", watch.received)
        session.invalidateAndCancel()
    }
}
