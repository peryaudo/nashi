// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

import Dispatch

private final class SessionProtocol_initial_upload_handler_payload_variant: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-session-fixture"
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let client else { return }
        if url.path == "/stall" {
            Self.started.signal()
            return
        }
        if url.path == "/error" {
            client.urlProtocol(self, didFailWithError: NSError(
                domain: "NashiSessionProbeError", code: 71, userInfo: ["fixture": "protocol"]))
            return
        }
        let body = Data(url.lastPathComponent.utf8)
        var headers = ["Content-Type": "application/octet-stream"]
        if url.path != "/no-length" { headers["Content-Length"] = String(body.count) }
        let response = HTTPURLResponse(url: url, statusCode: 201, httpVersion: "HTTP/1.1", headerFields: headers)!
        client.urlProtocol(self, didReceive: response, cacheStoragePolicy: url.path == "/cache/abc" ? .allowed : .notAllowed)
        if url.path.hasPrefix("/chunks/") {
            for byte in body { client.urlProtocol(self, didLoad: Data([byte])) }
        } else {
            client.urlProtocol(self, didLoad: body)
        }
        client.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

private func fixtureURL(_ path: String) -> URL {
    URL(string: "nashi-session-fixture://fixture.invalid" + path)!
}

private func configuration() -> URLSessionConfiguration {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [SessionProtocol_initial_upload_handler_payload_variant.self]
    config.urlCache = nil
    return config
}

private func waitFor(_ signal: DispatchSemaphore) {
    precondition(signal.wait(timeout: .now() + .milliseconds(220)) == .success,
                 "URLSession fixture did not reach the expected callback")
}

private func recordError(_ error: (any Error)?, _ r: Recorder, prefix: String = "error") {
    let nsError = error.map { $0 as NSError }
    r.record(prefix + "Domain", nsError?.domain)
    r.record(prefix + "Code", nsError?.code)
    r.record(prefix + "Keys", nsError?.userInfo.keys.sorted())
}

func probe_Foundation_URLSession_initial_upload_handler_payload_variant(_ r: Recorder) {
    let url = fixtureURL("/abc")
    var request = URLRequest(url: url)
    request.httpMethod = "POST"

    let session = URLSession(configuration: configuration())
    defer { session.invalidateAndCancel() }
    let task = session.uploadTask(with: request, from: Data([4, 0])) { _, _, _ in }
    r.record("state", task.state.rawValue)
    r.record("description", task.taskDescription)
    r.record("priority", Double(task.priority))
    r.record("earliestBeginDate", task.earliestBeginDate != nil)
    r.record("expectsToSend", task.countOfBytesClientExpectsToSend)
    r.record("expectsToReceive", task.countOfBytesClientExpectsToReceive)
    r.record("incremental", task.prefersIncrementalDelivery)
    r.record("delegate", task.delegate != nil)
    r.record("response", task.response != nil)
    r.record("error", task.error != nil)
}
