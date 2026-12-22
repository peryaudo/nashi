// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_posted_payload_reply_tally: Sendable {
    let total: Int64
    let completed: Int64
    let fraction: Double
    let indeterminate: Bool
    let finished: Bool
    init(_ p: Progress) {
        total = p.totalUnitCount
        completed = p.completedUnitCount
        fraction = p.fractionCompleted
        indeterminate = p.isIndeterminate
        finished = p.isFinished
    }
    var json: [String: Any] {
        ["total": total, "completed": completed, "fraction": fraction,
         "indeterminate": indeterminate, "finished": finished]
    }
}

private func note_posted_payload_reply_tally(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_posted_payload_reply_tally(p).json)
}

private final class Feed_posted_payload_reply_tally: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)
    nonisolated(unsafe) static var current: Feed_posted_payload_reply_tally?

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-taskprogress"
    }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        Self.current = self
        Self.started.signal()
    }
    override func stopLoading() {}

    func respond(_ length: Int?) {
        var headers = ["Content-Type": "application/octet-stream"]
        if let length { headers["Content-Length"] = String(length) }
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1",
                                       headerFields: headers)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
    }
    func send(_ count: Int) {
        client?.urlProtocol(self, didLoad: Data(repeating: 0x61, count: count))
    }
    func finish() { client?.urlProtocolDidFinishLoading(self) }
    func fail() {
        client?.urlProtocol(self, didFailWithError: NSError(domain: "NashiTaskProgressProbe", code: 41))
    }
}

private final class Watch_posted_payload_reply_tally: NSObject, URLSessionDataDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    let responded = DispatchSemaphore(value: 0)
    let delivered = DispatchSemaphore(value: 0)
    let completed = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var seen: [String: Counts_posted_payload_reply_tally] = [:]
    private var chunks = 0
    private var bytes = 0
    private var errorDomain: String?
    private var errorCode: Int?

    private func keep(_ key: String, _ task: URLSessionTask) {
        let counts = Counts_posted_payload_reply_tally(task.progress)
        lock.lock()
        seen[key] = counts
        lock.unlock()
    }
    private func step(_ length: Int, _ task: URLSessionTask) {
        lock.lock()
        chunks += 1
        bytes += length
        let key = "insideChunk" + String(chunks)
        lock.unlock()
        keep(key, task)
        delivered.signal()
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                    completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void) {
        keep("insideResponse", dataTask)
        completionHandler(.allow)
        responded.signal()
    }
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        step(data.count, dataTask)
    }
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64,
                    totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        step(Int(bytesWritten), downloadTask)
    }
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                    didFinishDownloadingTo location: URL) {
        keep("insideDownloaded", downloadTask)
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        keep("insideCompletion", task)
        let nsError = error.map { $0 as NSError }
        lock.lock()
        errorDomain = nsError?.domain
        errorCode = nsError?.code
        lock.unlock()
        completed.signal()
    }

    func report(_ r: Recorder, _ prefix: String = "") {
        lock.lock()
        defer { lock.unlock() }
        for key in seen.keys.sorted() { r.record(prefix + key, seen[key]!.json) }
        r.record(prefix + "deliveredBytes", bytes)
        r.record(prefix + "errorDomain", errorDomain)
        r.record(prefix + "errorCode", errorCode)
    }
}

private func await_posted_payload_reply_tally(_ signal: DispatchSemaphore, _ milliseconds: Int = 300) -> Bool {
    let arrived = signal.wait(timeout: .now() + .milliseconds(milliseconds)) == .success
    ProbeRunLoop.run(for: 0.02)
    return arrived
}

private func configuration_posted_payload_reply_tally() -> URLSessionConfiguration {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Feed_posted_payload_reply_tally.self]
    config.urlCache = nil
    return config
}

private func session_posted_payload_reply_tally(_ watch: Watch_posted_payload_reply_tally) -> URLSession {
    URLSession(configuration: configuration_posted_payload_reply_tally(), delegate: watch, delegateQueue: nil)
}

private func url_posted_payload_reply_tally() -> URL {
    URL(string: "nashi-taskprogress://fixture.invalid/item")!
}

private func begin_posted_payload_reply_tally(_ task: URLSessionTask) -> Feed_posted_payload_reply_tally? {
    task.resume()
    guard Feed_posted_payload_reply_tally.started.wait(timeout: .now() + .milliseconds(600)) == .success else { return nil }
    return Feed_posted_payload_reply_tally.current
}

private func post_posted_payload_reply_tally() -> URLRequest {
    var request = URLRequest(url: url_posted_payload_reply_tally())
    request.httpMethod = "POST"
    return request
}

func probe_Foundation_TaskProgress_posted_payload_reply_tally(_ r: Recorder) {
    let watch = Watch_posted_payload_reply_tally()
    let session = session_posted_payload_reply_tally(watch)
    let task = session.uploadTask(with: post_posted_payload_reply_tally(), from: Data(count: 640))
    let progress = task.progress
    note_posted_payload_reply_tally(r, "created", progress)
    guard let feed = begin_posted_payload_reply_tally(task) else { r.record("started", false); session.invalidateAndCancel(); return }
    feed.respond(1800)
    r.record("responseArrived", await_posted_payload_reply_tally(watch.responded))
    note_posted_payload_reply_tally(r, "afterResponse", progress)
    feed.send(450)
    r.record("chunk1Arrived", await_posted_payload_reply_tally(watch.delivered))
    note_posted_payload_reply_tally(r, "afterChunk1", progress)
    feed.send(1350)
    r.record("chunk2Arrived", await_posted_payload_reply_tally(watch.delivered))
    note_posted_payload_reply_tally(r, "afterChunk2", progress)
    feed.finish()
    r.record("completionArrived", await_posted_payload_reply_tally(watch.completed, 600))
    note_posted_payload_reply_tally(r, "afterCompletion", progress)
    r.record("finalState", task.state.rawValue)
    watch.report(r)
    session.invalidateAndCancel()
}
