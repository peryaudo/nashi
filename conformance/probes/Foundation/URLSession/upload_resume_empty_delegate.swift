// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class Fixture_upload_resume_empty_delegate: URLProtocol, @unchecked Sendable {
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
    configuration.protocolClasses = [Fixture_upload_resume_empty_delegate.self]
    return configuration
}

private struct ResumeResult: Sendable {
    let hasValue: Bool?
    let status: Int?
    let domain: String?
    let code: Int?
}

private final class ResumeCompletion: @unchecked Sendable {
    private let signal = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var result: ResumeResult?

    func finish(_ result: ResumeResult) {
        lock.lock()
        self.result = result
        lock.unlock()
        signal.signal()
    }

    func wait() -> ResumeResult? {
        guard signal.wait(timeout: .now() + .milliseconds(250)) == .success else { return nil }
        lock.lock()
        defer { lock.unlock() }
        return result
    }
}

private final class ResumeObserver: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    let completion = ResumeCompletion()

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        completion.finish(ResumeResult(hasValue: nil, status: (task.response as? HTTPURLResponse)?.statusCode,
                                       domain: error.map { ($0 as NSError).domain },
                                       code: error.map { ($0 as NSError).code }))
    }
}

func probe_Foundation_URLSession_upload_resume_empty_delegate(_ r: Recorder) {
    let token = Data()
    let observer = ResumeObserver()
    let resumedSession = URLSession(configuration: sessionConfiguration(), delegate: observer, delegateQueue: nil)
    defer { resumedSession.invalidateAndCancel() }
    r.record("beforeFactory", true)
    let task = resumedSession.uploadTask(withResumeData: token)
    r.record("returnedTask", true)
    r.record("originalScheme", task.originalRequest?.url?.scheme)
    r.record("originalPath", task.originalRequest?.url?.path)
    r.record("currentScheme", task.currentRequest?.url?.scheme)
    r.record("currentPath", task.currentRequest?.url?.path)
    r.record("initialState", task.state.rawValue)
    task.resume()
    let result = observer.completion.wait()
    r.record("completedAfterResume", result != nil)
    if let result {
        r.record("completionHasValue", result.hasValue)
        r.record("completionStatus", result.status)
        r.record("completionErrorDomain", result.domain)
        r.record("completionErrorCode", result.code)
    } else {
        task.cancel()
        let cancellation = observer.completion.wait()
        r.record("completedAfterCancel", cancellation != nil)
        r.record("cancelErrorDomain", cancellation?.domain)
        r.record("cancelErrorCode", cancellation?.code)
    }
    r.record("finalState", task.state.rawValue)
}
