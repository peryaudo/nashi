// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class Fixture_upload_resume_produced_delegate: URLProtocol, @unchecked Sendable {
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
    configuration.protocolClasses = [Fixture_upload_resume_produced_delegate.self]
    return configuration
}

private func awaitSignal(_ signal: DispatchSemaphore) {
    precondition(signal.wait(timeout: .now() + .milliseconds(280)) == .success, "Fixture callback did not arrive")
}

private final class ResumeReply: @unchecked Sendable {
    let finished = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var token: Data?

    var data: Data? {
        lock.lock()
        defer { lock.unlock() }
        return token
    }

    func accept(_ data: Data?) {
        lock.lock()
        token = data
        lock.unlock()
        finished.signal()
    }
}


private final class ResumeObserver: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    let completed = DispatchSemaphore(value: 0)
    let recorder: Recorder

    init(_ recorder: Recorder) { self.recorder = recorder }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        recorder.record("completionStatus", (task.response as? HTTPURLResponse)?.statusCode)
        recorder.record("completionErrorDomain", error.map { ($0 as NSError).domain })
        recorder.record("completionErrorCode", error.map { ($0 as NSError).code })
        completed.signal()
    }
}

func probe_Foundation_URLSession_upload_resume_produced_delegate(_ r: Recorder) {
    let session = URLSession(configuration: sessionConfiguration())
    defer { session.invalidateAndCancel() }

    var request = URLRequest(url: URL(string: "nashi-review://session-review.invalid/stall")!)
    request.httpMethod = "POST"
    let original = session.uploadTask(with: request, from: Data([1, 2]))
    original.resume()
    awaitSignal(Fixture_upload_resume_produced_delegate.started)
    let reply = ResumeReply()
    original.cancel(byProducingResumeData: reply.accept)
    awaitSignal(reply.finished)
    let input = reply.data
    r.record("producedToken", input != nil)
    r.record("producedEmptyToken", input?.isEmpty)
    guard let token = input else { return }

    let observer = ResumeObserver(r)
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
    let didComplete = observer.completed.wait(timeout: .now() + .milliseconds(280)) == .success
    r.record("completed", didComplete)
    if !didComplete {
        task.cancel()
        awaitSignal(observer.completed)
    }
}
