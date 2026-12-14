// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class RedirectProtocol: URLProtocol, @unchecked Sendable {
    static let original = URL(string: "nashi-decline-fixture://fixture.invalid/original")!
    static let destination = URL(string: "nashi-decline-fixture://fixture.invalid/destination")!

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == original.scheme
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let client else { return }
        if url == Self.original {
            let response = HTTPURLResponse(url: url, statusCode: 302, httpVersion: "HTTP/1.1",
                                           headerFields: ["Location": Self.destination.absoluteString])!
            client.urlProtocol(self, wasRedirectedTo: URLRequest(url: Self.destination), redirectResponse: response)
        } else {
            let response = HTTPURLResponse(url: url, statusCode: 201, httpVersion: "HTTP/1.1", headerFields: nil)!
            client.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client.urlProtocolDidFinishLoading(self)
        }
    }

    override func stopLoading() {}
}

private final class RedirectObserver: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    let decision = DispatchSemaphore(value: 0)
    let invalidated = DispatchSemaphore(value: 0)
    let recorder: Recorder

    init(_ recorder: Recorder) { self.recorder = recorder }

    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest,
                    completionHandler: @escaping @Sendable (URLRequest?) -> Void) {
        recorder.record("redirectStatus", response.statusCode)
        recorder.record("proposedPath", request.url?.path)
        recorder.record("originalPath", task.originalRequest?.url?.path)
        completionHandler(nil)
        decision.signal()
    }

    func urlSession(_ session: URLSession, didBecomeInvalidWithError error: (any Error)?) {
        invalidated.signal()
    }
}

func probe_Foundation_URLSession_redirect_decline(_ r: Recorder) {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [RedirectProtocol.self]
    let observer = RedirectObserver(r)
    let session = URLSession(configuration: config, delegate: observer, delegateQueue: nil)
    let task = session.dataTask(with: RedirectProtocol.original)
    task.resume()
    let decided = observer.decision.wait(timeout: .now() + .milliseconds(220)) == .success
    r.record("redirectCallback", decided)
    session.invalidateAndCancel()
    precondition(observer.invalidated.wait(timeout: .now() + .milliseconds(220)) == .success,
                 "Redirect fixture session did not invalidate")
    r.record("currentPath", task.currentRequest?.url?.path)
}
