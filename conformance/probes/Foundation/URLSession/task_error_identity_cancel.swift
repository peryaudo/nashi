// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class Fixture_task_error_identity_cancel: URLProtocol, @unchecked Sendable {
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
    configuration.protocolClasses = [Fixture_task_error_identity_cancel.self]
    return configuration
}

private func awaitSignal(_ signal: DispatchSemaphore) {
    precondition(signal.wait(timeout: .now() + .milliseconds(280)) == .success, "Fixture callback did not arrive")
}

private final class ErrorObserver: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    let done = DispatchSemaphore(value: 0)
    let recorder: Recorder

    init(_ recorder: Recorder) { self.recorder = recorder }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        recordTaskKeys(error, task, "callback", recorder)
        done.signal()
    }
}

private func recordTaskKeys(_ error: (any Error)?, _ task: URLSessionTask, _ prefix: String, _ r: Recorder) {
    let info = error.map { ($0 as NSError).userInfo } ?? [:]
    let failing = info["_NSURLErrorFailingURLSessionTaskErrorKey"]
    let related = info["_NSURLErrorRelatedURLSessionTaskErrorKey"]
    r.record(prefix + "FailingType", failing.map { String(describing: type(of: $0)) })
    r.record(prefix + "RelatedType", related.map { String(describing: type(of: $0)) })
    r.record(prefix + "FailingIsTask", (failing as? URLSessionTask) === task)
    r.record(prefix + "RelatedIsTask", (related as? URLSessionTask) === task)
    let entries = related as? [Any]
    r.record(prefix + "RelatedEntryTypes", entries?.map { String(describing: type(of: $0)) })
    r.record(prefix + "RelatedTaskMatches", entries?.map { ($0 as? URLSessionTask) === task })
    let label = failing as? String
    let labels = related as? [String]
    let identifier = String(task.taskIdentifier)
    r.record(prefix + "FailingStringEndsInTaskIdentifier", label?.hasSuffix("<" + identifier + ">"))
    r.record(prefix + "RelatedStringMatchesFailing", labels?.map { $0 == label })
    r.record(prefix + "RelatedStringEndsInTaskIdentifier", labels?.map { $0.hasSuffix("<" + identifier + ">") })
}

func probe_Foundation_URLSession_task_error_identity_cancel(_ r: Recorder) {
    let observer = ErrorObserver(r)
    let session = URLSession(configuration: sessionConfiguration(), delegate: observer, delegateQueue: nil)
    defer { session.invalidateAndCancel() }
    let task = session.dataTask(with: URL(string: "nashi-review://session-review.invalid/stall")!)
    task.resume()
    awaitSignal(Fixture_task_error_identity_cancel.started)
    task.cancel()
    awaitSignal(observer.done)
    recordTaskKeys(task.error, task, "taskError", r)
}
