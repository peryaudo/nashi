// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

// The path of each request names its case. The first is a control that is known to arrive.
private let cases_delegate_data_plain_response: [(label: String, type: String, http: Bool, size: Int)] = [
    ("control", "application/octet-stream", true, 1),
    ("octetByte", "application/octet-stream", false, 1),
    ("octetBlock", "application/octet-stream", false, 512),
    ("plainByte", "text/plain", false, 1),
    ("plainBlock", "text/plain", false, 512),
    ("httpPngBlock", "image/png", true, 512),
]

private final class Feeds_delegate_data_plain_response: @unchecked Sendable {
    private let lock = NSLock()
    private var feeds: [String: URLProtocol] = [:]

    func keep(_ label: String, _ feed: URLProtocol) {
        lock.lock()
        feeds[label] = feed
        lock.unlock()
    }
    func take(_ label: String) -> URLProtocol? {
        lock.lock()
        defer { lock.unlock() }
        return feeds[label]
    }
}

private final class Feed_delegate_data_plain_response: URLProtocol, @unchecked Sendable {
    static let feeds = Feeds_delegate_data_plain_response()

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-plain-response"
    }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        let label = request.url!.lastPathComponent
        guard let item = cases_delegate_data_plain_response.first(where: { $0.label == label }) else { return }
        let response: URLResponse
        if item.http {
            response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1",
                                       headerFields: ["Content-Type": item.type])!
        } else {
            response = URLResponse(url: request.url!, mimeType: item.type, expectedContentLength: -1,
                                   textEncodingName: nil)
        }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(repeating: 0x61, count: item.size))
        Self.feeds.keep(label, self)
    }
    override func stopLoading() {}

    func finish() { client?.urlProtocolDidFinishLoading(self) }
}

private final class Watch_delegate_data_plain_response: NSObject, URLSessionDataDelegate, @unchecked Sendable {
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
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        completed.signal()
    }
}

func probe_Foundation_URLSession_delegate_data_plain_response(_ r: Recorder) {
    // All loads are open at once, so that one wait serves every case.
    var loads: [(label: String, watch: Watch_delegate_data_plain_response, session: URLSession)] = []
    for item in cases_delegate_data_plain_response {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Feed_delegate_data_plain_response.self]
        config.urlCache = nil
        let watch = Watch_delegate_data_plain_response()
        let session = URLSession(configuration: config, delegate: watch, delegateQueue: nil)
        session.dataTask(with: URL(string: "nashi-plain-response://fixture.invalid/" + item.label)!).resume()
        loads.append((item.label, watch, session))
    }
    ProbeRunLoop.run(for: 0.4)
    for load in loads {
        r.record(load.label + "Sent", Feed_delegate_data_plain_response.feeds.take(load.label) != nil)
        r.record(load.label + "ArrivedBeforeEnd", load.watch.received > 0)
    }
    for load in loads {
        (Feed_delegate_data_plain_response.feeds.take(load.label) as? Feed_delegate_data_plain_response)?.finish()
    }
    let deadline = DispatchTime.now() + .milliseconds(300)
    for load in loads {
        r.record(load.label + "Completed", load.watch.completed.wait(timeout: deadline) == .success)
        r.record(load.label + "BytesAtEnd", load.watch.received)
        load.session.invalidateAndCancel()
    }
}
