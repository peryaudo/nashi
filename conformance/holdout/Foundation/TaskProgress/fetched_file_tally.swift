// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_fetched_file_tally: Sendable {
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

private func note_fetched_file_tally(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_fetched_file_tally(p).json)
}

private final class Feed_fetched_file_tally: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)
    nonisolated(unsafe) static var current: Feed_fetched_file_tally?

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

private final class Watch_fetched_file_tally: NSObject, URLSessionDataDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    let responded = DispatchSemaphore(value: 0)
    let delivered = DispatchSemaphore(value: 0)
    let completed = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var seen: [String: Counts_fetched_file_tally] = [:]
    private var chunks = 0
    private var bytes = 0
    private var errorDomain: String?
    private var errorCode: Int?

    private func keep(_ key: String, _ task: URLSessionTask) {
        let counts = Counts_fetched_file_tally(task.progress)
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

private func await_fetched_file_tally(_ signal: DispatchSemaphore, _ milliseconds: Int = 300) -> Bool {
    let arrived = signal.wait(timeout: .now() + .milliseconds(milliseconds)) == .success
    ProbeRunLoop.run(for: 0.02)
    return arrived
}

private func configuration_fetched_file_tally() -> URLSessionConfiguration {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Feed_fetched_file_tally.self]
    config.urlCache = nil
    return config
}

private func session_fetched_file_tally(_ watch: Watch_fetched_file_tally) -> URLSession {
    URLSession(configuration: configuration_fetched_file_tally(), delegate: watch, delegateQueue: nil)
}

private func url_fetched_file_tally() -> URL {
    URL(string: "nashi-taskprogress://fixture.invalid/item")!
}

private func begin_fetched_file_tally(_ task: URLSessionTask) -> Feed_fetched_file_tally? {
    task.resume()
    guard Feed_fetched_file_tally.started.wait(timeout: .now() + .milliseconds(600)) == .success else { return nil }
    return Feed_fetched_file_tally.current
}

func probe_Foundation_TaskProgress_fetched_file_tally(_ r: Recorder) {
    let watch = Watch_fetched_file_tally()
    let session = session_fetched_file_tally(watch)
    let task = session.downloadTask(with: url_fetched_file_tally())
    let progress = task.progress
    note_fetched_file_tally(r, "created", progress)
    guard let feed = begin_fetched_file_tally(task) else { r.record("started", false); session.invalidateAndCancel(); return }
    feed.respond(3200)
    r.record("responseArrived",
             ProbeRunLoop.run(until: { progress.completedUnitCount != 0 }, timeout: 0.3))
    note_fetched_file_tally(r, "afterResponse", progress)
    feed.send(800)
    r.record("chunk1Arrived", await_fetched_file_tally(watch.delivered))
    note_fetched_file_tally(r, "afterChunk1", progress)
    feed.send(2400)
    r.record("chunk2Arrived", await_fetched_file_tally(watch.delivered))
    note_fetched_file_tally(r, "afterChunk2", progress)
    feed.finish()
    r.record("completionArrived", await_fetched_file_tally(watch.completed, 600))
    note_fetched_file_tally(r, "afterCompletion", progress)
    r.record("finalState", task.state.rawValue)
    watch.report(r)
    session.invalidateAndCancel()
}
