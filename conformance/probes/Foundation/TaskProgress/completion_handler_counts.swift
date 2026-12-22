// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_completion_handler_counts: Sendable {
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

private func note_completion_handler_counts(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_completion_handler_counts(p).json)
}

private final class Feed_completion_handler_counts: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)
    nonisolated(unsafe) static var current: Feed_completion_handler_counts?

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

private final class Watch_completion_handler_counts: NSObject, URLSessionDataDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    let responded = DispatchSemaphore(value: 0)
    let delivered = DispatchSemaphore(value: 0)
    let completed = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var seen: [String: Counts_completion_handler_counts] = [:]
    private var chunks = 0
    private var bytes = 0
    private var errorDomain: String?
    private var errorCode: Int?

    private func keep(_ key: String, _ task: URLSessionTask) {
        let counts = Counts_completion_handler_counts(task.progress)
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

private func await_completion_handler_counts(_ signal: DispatchSemaphore, _ milliseconds: Int = 300) -> Bool {
    let arrived = signal.wait(timeout: .now() + .milliseconds(milliseconds)) == .success
    ProbeRunLoop.run(for: 0.02)
    return arrived
}

private func configuration_completion_handler_counts() -> URLSessionConfiguration {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Feed_completion_handler_counts.self]
    config.urlCache = nil
    return config
}

private func session_completion_handler_counts(_ watch: Watch_completion_handler_counts) -> URLSession {
    URLSession(configuration: configuration_completion_handler_counts(), delegate: watch, delegateQueue: nil)
}

private func url_completion_handler_counts() -> URL {
    URL(string: "nashi-taskprogress://fixture.invalid/item")!
}

private func begin_completion_handler_counts(_ task: URLSessionTask) -> Feed_completion_handler_counts? {
    task.resume()
    guard Feed_completion_handler_counts.started.wait(timeout: .now() + .milliseconds(600)) == .success else { return nil }
    return Feed_completion_handler_counts.current
}

private final class Box_completion_handler_counts: @unchecked Sendable {
    var progress: Progress?
    var inside: Counts_completion_handler_counts?
    func take() { inside = progress.map { Counts_completion_handler_counts($0) } }
}

func probe_Foundation_TaskProgress_completion_handler_counts(_ r: Recorder) {
    let session = URLSession(configuration: configuration_completion_handler_counts())
    let done = DispatchSemaphore(value: 0)
    let box = Box_completion_handler_counts()
    let task = session.dataTask(with: url_completion_handler_counts()) { _, _, _ in
        box.take()
        done.signal()
    }
    box.progress = task.progress
    guard let feed = begin_completion_handler_counts(task) else { r.record("started", false); session.invalidateAndCancel(); return }
    feed.respond(1500)
    feed.send(1500)
    ProbeRunLoop.run(for: 0.02)
    feed.finish()
    r.record("handlerArrived", await_completion_handler_counts(done, 600))
    r.record("insideHandler", box.inside?.json)
    note_completion_handler_counts(r, "afterHandler", task.progress)
    session.invalidateAndCancel()
}
