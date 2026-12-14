// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class Fixture_async_download_delegates: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)

    override class func canInit(with request: URLRequest) -> Bool {
        guard let url = request.url else { return false }
        return url.host == "session-review.invalid" && (url.scheme == "nashi-review" || url.scheme == "http")
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let client else { return }
        if url.path == "/stall" {
            Self.started.signal()
            return
        }
        if url.path == "/failure" {
            client.urlProtocol(self, didFailWithError: NSError(domain: "SessionReviewError", code: 72))
            return
        }
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                       headerFields: ["Content-Length": "3"])!
        client.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client.urlProtocol(self, didLoad: Data([1, 2, 3]))
        client.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

private func sessionConfiguration() -> URLSessionConfiguration {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.urlCache = nil
    configuration.protocolClasses = [Fixture_async_download_delegates.self]
    return configuration
}

private func awaitSignal(_ signal: DispatchSemaphore) {
    precondition(signal.wait(timeout: .now() + .milliseconds(280)) == .success, "Fixture callback did not arrive")
}

private final class EventLog: @unchecked Sendable {
    private let lock = NSLock()
    private var events: [String] = []

    func append(_ event: String) {
        lock.lock()
        events.append(event)
        lock.unlock()
    }

    func snapshot() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return events
    }
}

private final class SessionObserver: NSObject, URLSessionDataDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    let log = EventLog()
    let invalidated = DispatchSemaphore(value: 0)

    func urlSession(_ session: URLSession, didCreateTask task: URLSessionTask) { log.append("create") }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        log.append("complete")
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        log.append("data")
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        log.append("download")
    }

    func urlSession(_ session: URLSession, didBecomeInvalidWithError error: (any Error)?) {
        log.append("invalidate")
        invalidated.signal()
    }
}

private final class TaskObserver: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    let log = EventLog()

    func urlSession(_ session: URLSession, didCreateTask task: URLSessionTask) { log.append("create") }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        log.append("complete")
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64,
                    totalBytesSent: Int64, totalBytesExpectedToSend: Int64) {
        log.append("sent")
    }
}

func probe_Foundation_URLSession_async_download_delegates(_ r: Recorder) {
    let sessionObserver = SessionObserver()
    let taskObserver = TaskObserver()
    let session = URLSession(configuration: sessionConfiguration(), delegate: sessionObserver, delegateQueue: nil)
    var request = URLRequest(url: URL(string: "nashi-review://session-review.invalid/transfer")!)
    request.httpMethod = "GET"
    let returned = DispatchSemaphore(value: 0)
    Task.detached { [request] in
        defer {
            sessionObserver.log.append("return")
            taskObserver.log.append("return")
            returned.signal()
        }
        do {
            let (value, response) = try await session.download(for: request, delegate: taskObserver)
            try? FileManager.default.removeItem(at: value)
            r.record("status", (response as? HTTPURLResponse)?.statusCode)
        } catch {
            r.record("error", (error as NSError).code)
        }
    }
    awaitSignal(returned)
    session.finishTasksAndInvalidate()
    awaitSignal(sessionObserver.invalidated)
    r.record("sessionCallbacks", sessionObserver.log.snapshot())
    r.record("taskCallbacks", taskObserver.log.snapshot())
}
