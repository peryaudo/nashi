// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class Feed_delegate_data_plain_text_block: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)
    nonisolated(unsafe) static var current: Feed_delegate_data_plain_text_block?

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-plain-block"
    }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        Self.current = self
        Self.started.signal()
    }
    override func stopLoading() {}

    func respond(type: String, length: Int?) {
        var headers: [String: String] = [:]
        headers["Content-Type"] = type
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

private final class Watch_delegate_data_plain_text_block: NSObject, URLSessionDataDelegate, @unchecked Sendable {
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

func probe_Foundation_URLSession_delegate_data_plain_text_block(_ r: Recorder) {
    let cases: [(label: String, type: String, declared: Bool, size: Int)] = [
        ("plainBlockDeclared", "text/plain", true, 512),
        ("plainBlockUndeclared", "text/plain", false, 512),
    ]
    for item in cases {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Feed_delegate_data_plain_text_block.self]
        config.urlCache = nil
        let watch = Watch_delegate_data_plain_text_block()
        let session = URLSession(configuration: config, delegate: watch, delegateQueue: nil)
        session.dataTask(with: URL(string: "nashi-plain-block://fixture.invalid/item")!).resume()
        guard Feed_delegate_data_plain_text_block.started.wait(timeout: .now() + .milliseconds(200)) == .success,
              let feed = Feed_delegate_data_plain_text_block.current else {
            r.record(item.label + "Started", false)
            session.invalidateAndCancel()
            continue
        }
        feed.respond(type: item.type, length: item.declared ? item.size + 100 : nil)
        feed.send(item.size)
        r.record(item.label + "ArrivedBeforeEnd",
                 watch.delivered.wait(timeout: .now() + .milliseconds(90)) == .success)
        r.record(item.label + "BytesBeforeEnd", watch.received)
        feed.send(100)
        feed.finish()
        r.record(item.label + "Completed", watch.completed.wait(timeout: .now() + .milliseconds(150)) == .success)
        r.record(item.label + "BytesAtEnd", watch.received)
        session.invalidateAndCancel()
    }
}
