// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class ChunkLog: @unchecked Sendable {
    private let lock = NSLock()
    private var events: [String] = []
    private var releaseChunk: (@Sendable () -> Void)?
    private var gateOpen = false

    func append(_ event: String) {
        lock.lock()
        events.append(event)
        lock.unlock()
    }

    func prepare(_ release: @escaping @Sendable () -> Void) {
        lock.lock()
        let alreadyOpen = gateOpen
        if !alreadyOpen { releaseChunk = release }
        lock.unlock()
        if alreadyOpen { release() }
    }

    func release() {
        lock.lock()
        gateOpen = true
        let release = releaseChunk
        releaseChunk = nil
        lock.unlock()
        release?()
    }

    func snapshot() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return events
    }
}

private final class Fixture_suspend_resume_between_chunks_without_length: URLProtocol, @unchecked Sendable {
    static let log = ChunkLog()

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-chunks"
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let client else { return }
        Self.log.append("start")
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                       headerFields: nil)!
        client.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client.urlProtocol(self, didLoad: Data([1]))
        Self.log.prepare { [weak self] in
            guard let self, let client = self.client else { return }
            client.urlProtocol(self, didLoad: Data([2, 3]))
            client.urlProtocolDidFinishLoading(self)
        }
    }

    override func stopLoading() { Self.log.append("stop") }
}

private final class ChunkObserver: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let first = DispatchSemaphore(value: 0)
    let complete = DispatchSemaphore(value: 0)
    let log = ChunkLog()

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                    completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void) {
        log.append("response:" + String(dataTask.state.rawValue) + ":" + String(dataTask.countOfBytesReceived))
        completionHandler(.allow)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        log.append("data:" + String(data.count) + ":" + String(dataTask.state.rawValue) + ":" +
                   String(dataTask.countOfBytesReceived))
        if data == Data([1]) { first.signal() }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        log.append("complete:" + String(task.state.rawValue) + ":" + String(task.countOfBytesReceived))
        complete.signal()
    }
}

func probe_Foundation_URLSession_suspend_resume_between_chunks_without_length(_ r: Recorder) {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [Fixture_suspend_resume_between_chunks_without_length.self]
    let observer = ChunkObserver()
    let session = URLSession(configuration: configuration, delegate: observer, delegateQueue: nil)
    defer { session.invalidateAndCancel() }
    let task = session.dataTask(with: URL(string: "nashi-chunks://session-review.invalid/body")!)
    task.resume()
    let receivedFirst = observer.first.wait(timeout: .now() + .milliseconds(220)) == .success
    r.record("receivedFirstBeforeRelease", receivedFirst)
    r.record("stateBeforeSuspend", task.state.rawValue)
    r.record("bytesBeforeSuspend", task.countOfBytesReceived)
    task.suspend()
    r.record("stateBetweenChunks", task.state.rawValue)
    r.record("bytesBetweenChunks", task.countOfBytesReceived)
    task.resume()
    r.record("stateBeforeRelease", task.state.rawValue)
    r.record("bytesBeforeRelease", task.countOfBytesReceived)
    Fixture_suspend_resume_between_chunks_without_length.log.release()
    let completed = observer.complete.wait(timeout: .now() + .milliseconds(220)) == .success
    r.record("completedAfterRelease", completed)
    if !completed {
        task.cancel()
        r.record("completedAfterCancel", observer.complete.wait(timeout: .now() + .milliseconds(220)) == .success)
    }
    r.record("finalState", task.state.rawValue)
    r.record("finalBytesReceived", task.countOfBytesReceived)
    r.record("protocolCalls", Fixture_suspend_resume_between_chunks_without_length.log.snapshot())
    r.record("delegateCalls", observer.log.snapshot())
}
