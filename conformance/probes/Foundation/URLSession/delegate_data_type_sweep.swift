// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

// The path of each request names its case. The first is a control that is known to arrive.
private let cases_delegate_data_type_sweep: [(label: String, type: String, nosniff: Bool)] = [
    ("control", "application/octet-stream", false),
    ("css", "text/css", false),
    ("csv", "text/csv", false),
    ("textXml", "text/xml", false),
    ("applicationXml", "application/xml", false),
    ("pdf", "application/pdf", false),
    ("javascript", "application/javascript", false),
    ("zip", "application/zip", false),
    ("jpeg", "image/jpeg", false),
    ("svg", "image/svg+xml", false),
    ("mpeg", "audio/mpeg", false),
    ("mp4", "video/mp4", false),
    ("mixed", "multipart/mixed", false),
    ("unknown", "application/x-nashi", false),
    ("plainNosniff", "text/plain", true),
]

private final class Feeds_delegate_data_type_sweep: @unchecked Sendable {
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

private final class Feed_delegate_data_type_sweep: URLProtocol, @unchecked Sendable {
    static let feeds = Feeds_delegate_data_type_sweep()

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-type-sweep"
    }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        let label = request.url!.lastPathComponent
        guard let item = cases_delegate_data_type_sweep.first(where: { $0.label == label }) else { return }
        var headers = ["Content-Type": item.type]
        if item.nosniff { headers["X-Content-Type-Options"] = "nosniff" }
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1",
                                       headerFields: headers)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data([0x61]))
        Self.feeds.keep(label, self)
    }
    override func stopLoading() {}

    func finish() { client?.urlProtocolDidFinishLoading(self) }
}

private final class Watch_delegate_data_type_sweep: NSObject, URLSessionDataDelegate, @unchecked Sendable {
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

func probe_Foundation_URLSession_delegate_data_type_sweep(_ r: Recorder) {
    // All loads are open at once, so that one wait serves every case.
    var loads: [(label: String, watch: Watch_delegate_data_type_sweep, session: URLSession)] = []
    for item in cases_delegate_data_type_sweep {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Feed_delegate_data_type_sweep.self]
        config.urlCache = nil
        let watch = Watch_delegate_data_type_sweep()
        let session = URLSession(configuration: config, delegate: watch, delegateQueue: nil)
        session.dataTask(with: URL(string: "nashi-type-sweep://fixture.invalid/" + item.label)!).resume()
        loads.append((item.label, watch, session))
    }
    ProbeRunLoop.run(for: 0.4)
    for load in loads {
        r.record(load.label + "Sent", Feed_delegate_data_type_sweep.feeds.take(load.label) != nil)
        r.record(load.label + "ArrivedBeforeEnd", load.watch.received > 0)
    }
    for load in loads {
        (Feed_delegate_data_type_sweep.feeds.take(load.label) as? Feed_delegate_data_type_sweep)?.finish()
    }
    let deadline = DispatchTime.now() + .milliseconds(300)
    for load in loads {
        r.record(load.label + "Completed", load.watch.completed.wait(timeout: deadline) == .success)
        r.record(load.label + "BytesAtEnd", load.watch.received)
        load.session.invalidateAndCancel()
    }
}
