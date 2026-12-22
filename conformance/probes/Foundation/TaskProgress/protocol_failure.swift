// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_protocol_failure: Sendable {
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

private func note_protocol_failure(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_protocol_failure(p).json)
}

private final class Feed_protocol_failure: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)
    nonisolated(unsafe) static var current: Feed_protocol_failure?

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

private final class Watch_protocol_failure: NSObject, URLSessionDataDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    let responded = DispatchSemaphore(value: 0)
    let delivered = DispatchSemaphore(value: 0)
    let completed = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var seen: [String: Counts_protocol_failure] = [:]
    private var chunks = 0
    private var bytes = 0
    private var errorDomain: String?
    private var errorCode: Int?

    private func keep(_ key: String, _ task: URLSessionTask) {
        let counts = Counts_protocol_failure(task.progress)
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

private func await_protocol_failure(_ signal: DispatchSemaphore, _ milliseconds: Int = 300) -> Bool {
    let arrived = signal.wait(timeout: .now() + .milliseconds(milliseconds)) == .success
    ProbeRunLoop.run(for: 0.02)
    return arrived
}

private func configuration_protocol_failure() -> URLSessionConfiguration {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Feed_protocol_failure.self]
    config.urlCache = nil
    return config
}

private func session_protocol_failure(_ watch: Watch_protocol_failure) -> URLSession {
    URLSession(configuration: configuration_protocol_failure(), delegate: watch, delegateQueue: nil)
}

private func url_protocol_failure() -> URL {
    URL(string: "nashi-taskprogress://fixture.invalid/item")!
}

private func begin_protocol_failure(_ task: URLSessionTask) -> Feed_protocol_failure? {
    task.resume()
    guard Feed_protocol_failure.started.wait(timeout: .now() + .milliseconds(600)) == .success else { return nil }
    return Feed_protocol_failure.current
}

func probe_Foundation_TaskProgress_protocol_failure(_ r: Recorder) {
    for (label, chunk) in [("early", 0), ("partway", 300)] {
        let watch = Watch_protocol_failure()
        let session = session_protocol_failure(watch)
        let task = session.dataTask(with: url_protocol_failure())
        let progress = task.progress
        guard let feed = begin_protocol_failure(task) else { r.record(label + "Started", false); session.invalidateAndCancel(); continue }
        if chunk > 0 {
            feed.respond(1200)
            r.record(label + "ResponseArrived", await_protocol_failure(watch.responded))
            feed.send(chunk)
            r.record(label + "ChunkArrived", await_protocol_failure(watch.delivered))
        }
        feed.fail()
        r.record(label + "CompletionArrived", await_protocol_failure(watch.completed, 400))
        note_protocol_failure(r, label + "AfterFailure", progress)
        r.record(label + "Cancelled", progress.isCancelled)
        r.record(label + "State", task.state.rawValue)
        watch.report(r, label)
        session.invalidateAndCancel()
    }
}
