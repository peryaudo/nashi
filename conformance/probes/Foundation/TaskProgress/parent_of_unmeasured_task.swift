// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_parent_of_unmeasured_task: Sendable {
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

private func note_parent_of_unmeasured_task(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_parent_of_unmeasured_task(p).json)
}

private final class Feed_parent_of_unmeasured_task: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)
    nonisolated(unsafe) static var current: Feed_parent_of_unmeasured_task?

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

private final class Watch_parent_of_unmeasured_task: NSObject, URLSessionDataDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    let responded = DispatchSemaphore(value: 0)
    let delivered = DispatchSemaphore(value: 0)
    let completed = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var seen: [String: Counts_parent_of_unmeasured_task] = [:]
    private var chunks = 0
    private var bytes = 0
    private var errorDomain: String?
    private var errorCode: Int?

    private func keep(_ key: String, _ task: URLSessionTask) {
        let counts = Counts_parent_of_unmeasured_task(task.progress)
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

private func await_parent_of_unmeasured_task(_ signal: DispatchSemaphore, _ milliseconds: Int = 300) -> Bool {
    let arrived = signal.wait(timeout: .now() + .milliseconds(milliseconds)) == .success
    ProbeRunLoop.run(for: 0.02)
    return arrived
}

private func configuration_parent_of_unmeasured_task() -> URLSessionConfiguration {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Feed_parent_of_unmeasured_task.self]
    config.urlCache = nil
    return config
}

private func session_parent_of_unmeasured_task(_ watch: Watch_parent_of_unmeasured_task) -> URLSession {
    URLSession(configuration: configuration_parent_of_unmeasured_task(), delegate: watch, delegateQueue: nil)
}

private func url_parent_of_unmeasured_task() -> URL {
    URL(string: "nashi-taskprogress://fixture.invalid/item")!
}

private func begin_parent_of_unmeasured_task(_ task: URLSessionTask) -> Feed_parent_of_unmeasured_task? {
    task.resume()
    guard Feed_parent_of_unmeasured_task.started.wait(timeout: .now() + .milliseconds(600)) == .success else { return nil }
    return Feed_parent_of_unmeasured_task.current
}

func probe_Foundation_TaskProgress_parent_of_unmeasured_task(_ r: Recorder) {
    let watch = Watch_parent_of_unmeasured_task()
    let session = session_parent_of_unmeasured_task(watch)
    let task = session.dataTask(with: url_parent_of_unmeasured_task())
    let parent = Progress.discreteProgress(totalUnitCount: 10)
    parent.addChild(task.progress, withPendingUnitCount: 10)
    note_parent_of_unmeasured_task(r, "parentCreated", parent)
    guard let feed = begin_parent_of_unmeasured_task(task) else { r.record("started", false); session.invalidateAndCancel(); return }
    feed.respond(nil)
    r.record("responseArrived", await_parent_of_unmeasured_task(watch.responded))
    note_parent_of_unmeasured_task(r, "parentAfterResponse", parent)
    feed.send(250)
    r.record("chunk1Arrived", await_parent_of_unmeasured_task(watch.delivered))
    note_parent_of_unmeasured_task(r, "parentAfterChunk1", parent)
    note_parent_of_unmeasured_task(r, "childAfterChunk1", task.progress)
    feed.send(750)
    r.record("chunk2Arrived", await_parent_of_unmeasured_task(watch.delivered))
    note_parent_of_unmeasured_task(r, "parentAfterChunk2", parent)
    note_parent_of_unmeasured_task(r, "childAfterChunk2", task.progress)
    feed.finish()
    r.record("completionArrived", await_parent_of_unmeasured_task(watch.completed, 600))
    note_parent_of_unmeasured_task(r, "parentAfterEnd", parent)
    note_parent_of_unmeasured_task(r, "childAfterEnd", task.progress)
    session.invalidateAndCancel()
}
