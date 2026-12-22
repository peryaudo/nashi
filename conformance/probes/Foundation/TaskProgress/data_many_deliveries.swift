// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private final class Feed_data_many_deliveries: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)
    nonisolated(unsafe) static var current: Feed_data_many_deliveries?

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-taskprogress"
    }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        Self.current = self
        Self.started.signal()
    }
    override func stopLoading() {}

    func respond() {
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1",
                                       headerFields: ["Content-Type": "application/octet-stream"])!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
    }
    func send() { client?.urlProtocol(self, didLoad: Data(repeating: 0x61, count: 3)) }
    func finish() { client?.urlProtocolDidFinishLoading(self) }
}

private final class Watch_data_many_deliveries: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let delivered = DispatchSemaphore(value: 0)
    let completed = DispatchSemaphore(value: 0)

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        delivered.signal()
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        completed.signal()
    }
}

private func note_data_many_deliveries(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, ["total": p.totalUnitCount, "completed": p.completedUnitCount,
                   "fraction": p.fractionCompleted, "finished": p.isFinished] as [String: Any])
}

func probe_Foundation_TaskProgress_data_many_deliveries(_ r: Recorder) {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Feed_data_many_deliveries.self]
    config.urlCache = nil
    let watch = Watch_data_many_deliveries()
    let session = URLSession(configuration: config, delegate: watch, delegateQueue: nil)
    let task = session.dataTask(with: URL(string: "nashi-taskprogress://fixture.invalid/item")!)
    let progress = task.progress
    task.resume()
    guard Feed_data_many_deliveries.started.wait(timeout: .now() + .milliseconds(300)) == .success,
          let feed = Feed_data_many_deliveries.current else {
        r.record("started", false)
        session.invalidateAndCancel()
        return
    }
    feed.respond()
    // Each piece is awaited before the next is sent, so that the loading system cannot join them.
    var arrived = 0
    for index in 1...150 {
        feed.send()
        guard watch.delivered.wait(timeout: .now() + .milliseconds(100)) == .success else { break }
        arrived = index
        if index == 1 || index == 99 || index == 100 || index == 120 || index == 150 {
            ProbeRunLoop.run(for: 0.01)
            note_data_many_deliveries(r, "after" + String(index), progress)
        }
    }
    r.record("deliveriesArrived", arrived)
    feed.finish()
    r.record("completionArrived", watch.completed.wait(timeout: .now() + .milliseconds(200)) == .success)
    ProbeRunLoop.run(for: 0.02)
    note_data_many_deliveries(r, "afterCompletion", progress)
    session.invalidateAndCancel()
}
