// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_download_unknown_length: Sendable {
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

private func note_download_unknown_length(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_download_unknown_length(p).json)
}

private final class Feed_download_unknown_length: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)
    nonisolated(unsafe) static var current: Feed_download_unknown_length?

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

private final class Watch_download_unknown_length: NSObject, URLSessionDataDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    let responded = DispatchSemaphore(value: 0)
    let delivered = DispatchSemaphore(value: 0)
    let completed = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var seen: [String: Counts_download_unknown_length] = [:]
    private var chunks = 0
    private var bytes = 0
    private var errorDomain: String?
    private var errorCode: Int?

    private func keep(_ key: String, _ task: URLSessionTask) {
        let counts = Counts_download_unknown_length(task.progress)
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

private func await_download_unknown_length(_ signal: DispatchSemaphore, _ milliseconds: Int = 300) -> Bool {
    let arrived = signal.wait(timeout: .now() + .milliseconds(milliseconds)) == .success
    ProbeRunLoop.run(for: 0.02)
    return arrived
}

private func configuration_download_unknown_length() -> URLSessionConfiguration {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Feed_download_unknown_length.self]
    config.urlCache = nil
    return config
}

private func session_download_unknown_length(_ watch: Watch_download_unknown_length) -> URLSession {
    URLSession(configuration: configuration_download_unknown_length(), delegate: watch, delegateQueue: nil)
}

private func url_download_unknown_length() -> URL {
    URL(string: "nashi-taskprogress://fixture.invalid/item")!
}

private func begin_download_unknown_length(_ task: URLSessionTask) -> Feed_download_unknown_length? {
    task.resume()
    guard Feed_download_unknown_length.started.wait(timeout: .now() + .milliseconds(600)) == .success else { return nil }
    return Feed_download_unknown_length.current
}

func probe_Foundation_TaskProgress_download_unknown_length(_ r: Recorder) {
    let watch = Watch_download_unknown_length()
    let session = session_download_unknown_length(watch)
    let task = session.downloadTask(with: url_download_unknown_length())
    let progress = task.progress
    note_download_unknown_length(r, "created", progress)
    guard let feed = begin_download_unknown_length(task) else { r.record("started", false); session.invalidateAndCancel(); return }
    feed.respond(nil)
    r.record("responseArrived",
             ProbeRunLoop.run(until: { progress.completedUnitCount != 0 }, timeout: 0.3))
    note_download_unknown_length(r, "afterResponse", progress)
    feed.send(500)
    r.record("chunk1Arrived", await_download_unknown_length(watch.delivered))
    note_download_unknown_length(r, "afterChunk1", progress)
    feed.send(1500)
    r.record("chunk2Arrived", await_download_unknown_length(watch.delivered))
    note_download_unknown_length(r, "afterChunk2", progress)
    feed.finish()
    r.record("completionArrived", await_download_unknown_length(watch.completed, 600))
    note_download_unknown_length(r, "afterCompletion", progress)
    r.record("finalState", task.state.rawValue)
    watch.report(r)
    session.invalidateAndCancel()
}
