// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_upload_from_file: Sendable {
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

private func note_upload_from_file(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_upload_from_file(p).json)
}

private final class Feed_upload_from_file: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)
    nonisolated(unsafe) static var current: Feed_upload_from_file?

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

private final class Watch_upload_from_file: NSObject, URLSessionDataDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    let responded = DispatchSemaphore(value: 0)
    let delivered = DispatchSemaphore(value: 0)
    let completed = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var seen: [String: Counts_upload_from_file] = [:]
    private var chunks = 0
    private var bytes = 0
    private var errorDomain: String?
    private var errorCode: Int?

    private func keep(_ key: String, _ task: URLSessionTask) {
        let counts = Counts_upload_from_file(task.progress)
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

private func await_upload_from_file(_ signal: DispatchSemaphore, _ milliseconds: Int = 300) -> Bool {
    let arrived = signal.wait(timeout: .now() + .milliseconds(milliseconds)) == .success
    ProbeRunLoop.run(for: 0.02)
    return arrived
}

private func configuration_upload_from_file() -> URLSessionConfiguration {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Feed_upload_from_file.self]
    config.urlCache = nil
    return config
}

private func session_upload_from_file(_ watch: Watch_upload_from_file) -> URLSession {
    URLSession(configuration: configuration_upload_from_file(), delegate: watch, delegateQueue: nil)
}

private func url_upload_from_file() -> URL {
    URL(string: "nashi-taskprogress://fixture.invalid/item")!
}

private func begin_upload_from_file(_ task: URLSessionTask) -> Feed_upload_from_file? {
    task.resume()
    guard Feed_upload_from_file.started.wait(timeout: .now() + .milliseconds(600)) == .success else { return nil }
    return Feed_upload_from_file.current
}

private func post_upload_from_file() -> URLRequest {
    var request = URLRequest(url: url_upload_from_file())
    request.httpMethod = "POST"
    return request
}

func probe_Foundation_TaskProgress_upload_from_file(_ r: Recorder) {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-taskprogress-upload-body")
    r.record("fileWritten", (try? Data(count: 300).write(to: file)) != nil)
    defer { try? FileManager.default.removeItem(at: file) }
    let watch = Watch_upload_from_file()
    let session = session_upload_from_file(watch)
    let task = session.uploadTask(with: post_upload_from_file(), fromFile: file)
    let progress = task.progress
    note_upload_from_file(r, "created", progress)
    guard let feed = begin_upload_from_file(task) else { r.record("started", false); session.invalidateAndCancel(); return }
    feed.respond(900)
    r.record("responseArrived", await_upload_from_file(watch.responded))
    note_upload_from_file(r, "afterResponse", progress)
    feed.send(350)
    r.record("chunk1Arrived", await_upload_from_file(watch.delivered))
    note_upload_from_file(r, "afterChunk1", progress)
    feed.send(550)
    r.record("chunk2Arrived", await_upload_from_file(watch.delivered))
    note_upload_from_file(r, "afterChunk2", progress)
    feed.finish()
    r.record("completionArrived", await_upload_from_file(watch.completed, 600))
    note_upload_from_file(r, "afterCompletion", progress)
    r.record("finalState", task.state.rawValue)
    watch.report(r)
    session.invalidateAndCancel()
}
