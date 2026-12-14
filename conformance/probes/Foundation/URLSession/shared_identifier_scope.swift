// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

import Dispatch

private final class SessionProtocol_shared_identifier_scope: URLProtocol, @unchecked Sendable {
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
    config.protocolClasses = [SessionProtocol_shared_identifier_scope.self]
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

func probe_Foundation_URLSession_shared_identifier_scope(_ r: Recorder) {
    let configured = URLSession(configuration: configuration())
    defer { configured.invalidateAndCancel() }
    let shared = URLSession.shared
    let url = fixtureURL("/identifier")
    let before = shared.dataTask(with: url)
    let local = [configured.dataTask(with: url), configured.dataTask(with: url), configured.dataTask(with: url)]
    let after = shared.dataTask(with: url)
    defer { before.cancel(); after.cancel() }
    r.record("sharedStepAcrossConfiguredCreations", after.taskIdentifier - before.taskIdentifier)
    r.record("configuredIdentifiers", local.map { $0.taskIdentifier })
}
