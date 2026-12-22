// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_parent_adds_completed_task: Sendable {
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

private func note_parent_adds_completed_task(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_parent_adds_completed_task(p).json)
}

private final class Feed_parent_adds_completed_task: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)
    nonisolated(unsafe) static var current: Feed_parent_adds_completed_task?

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

private final class Watch_parent_adds_completed_task: NSObject, URLSessionDataDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    let responded = DispatchSemaphore(value: 0)
    let delivered = DispatchSemaphore(value: 0)
    let completed = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var seen: [String: Counts_parent_adds_completed_task] = [:]
    private var chunks = 0
    private var bytes = 0
    private var errorDomain: String?
    private var errorCode: Int?

    private func keep(_ key: String, _ task: URLSessionTask) {
        let counts = Counts_parent_adds_completed_task(task.progress)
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

private func await_parent_adds_completed_task(_ signal: DispatchSemaphore, _ milliseconds: Int = 300) -> Bool {
    let arrived = signal.wait(timeout: .now() + .milliseconds(milliseconds)) == .success
    ProbeRunLoop.run(for: 0.02)
    return arrived
}

private func configuration_parent_adds_completed_task() -> URLSessionConfiguration {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Feed_parent_adds_completed_task.self]
    config.urlCache = nil
    return config
}

private func session_parent_adds_completed_task(_ watch: Watch_parent_adds_completed_task) -> URLSession {
    URLSession(configuration: configuration_parent_adds_completed_task(), delegate: watch, delegateQueue: nil)
}

private func url_parent_adds_completed_task() -> URL {
    URL(string: "nashi-taskprogress://fixture.invalid/item")!
}

private func begin_parent_adds_completed_task(_ task: URLSessionTask) -> Feed_parent_adds_completed_task? {
    task.resume()
    guard Feed_parent_adds_completed_task.started.wait(timeout: .now() + .milliseconds(600)) == .success else { return nil }
    return Feed_parent_adds_completed_task.current
}

private func key_parent_adds_completed_task(_ prefix: String, _ name: String) -> String {
    prefix.isEmpty ? name : prefix + String(name.prefix(1)).uppercased() + String(name.dropFirst())
}

func probe_Foundation_TaskProgress_parent_adds_completed_task(_ r: Recorder) {
    var held: [Progress] = []
    for label in ["data", "upload", "download", "failed"] {
        // The data transfer keeps the unprefixed keys.
        let prefix = label == "data" ? "" : label
        let watch = Watch_parent_adds_completed_task()
        let session = session_parent_adds_completed_task(watch)
        let task: URLSessionTask
        if label == "upload" {
            var request = URLRequest(url: url_parent_adds_completed_task())
            request.httpMethod = "POST"
            task = session.uploadTask(with: request, from: Data(count: 300))
        } else if label == "download" {
            task = session.downloadTask(with: url_parent_adds_completed_task())
        } else {
            task = session.dataTask(with: url_parent_adds_completed_task())
        }
        let progress = task.progress
        held.append(progress)
        guard let feed = begin_parent_adds_completed_task(task) else {
            r.record(label + "Started", false)
            session.invalidateAndCancel()
            continue
        }
        feed.respond(1400)
        if label == "download" {
            ProbeRunLoop.run(for: 0.02)
        } else {
            r.record(key_parent_adds_completed_task(prefix, "responseArrived"),
                     await_parent_adds_completed_task(watch.responded, 150))
        }
        let size = label == "failed" ? 600 : 1400
        feed.send(size)
        r.record(key_parent_adds_completed_task(prefix, "chunkArrived"),
                 await_parent_adds_completed_task(watch.delivered, 150))
        if label == "failed" { feed.fail() } else { feed.finish() }
        r.record(key_parent_adds_completed_task(prefix, "completionArrived"),
                 await_parent_adds_completed_task(watch.completed, 200))
        note_parent_adds_completed_task(r, label + "ChildBeforeAdding", progress)
        let parent = Progress.discreteProgress(totalUnitCount: 8)
        parent.addChild(progress, withPendingUnitCount: 3)
        note_parent_adds_completed_task(r, key_parent_adds_completed_task(prefix, "parent"), parent)
        session.invalidateAndCancel()
    }
}
