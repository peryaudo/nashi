// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

import Dispatch

private final class SessionProtocol_handler_response_identity: URLProtocol, @unchecked Sendable {

    static let facts = Facts()
    static let response = HTTPURLResponse(url: fixtureURL("/inspect"), statusCode: 202, httpVersion: "HTTP/1.1",
                                         headerFields: nil)!

    final class Facts: @unchecked Sendable {
        private let lock = NSLock()
        private weak var expectedTask: URLSessionTask?
        private var requestChecks = 0
        private var taskChecks = 0

        func expect(_ task: URLSessionTask?) {
            lock.lock()
            defer { lock.unlock() }
            expectedTask = task
            if task == nil {
                requestChecks = 0
                taskChecks = 0
            }
        }

        func count(task: Bool) {
            lock.lock()
            defer { lock.unlock() }
            if task { taskChecks += 1 } else { requestChecks += 1 }
        }

        func inspect(_ protocolInstance: URLProtocol) -> [String: String] {
            lock.lock()
            defer { lock.unlock() }
            let request = protocolInstance.request
            return ["configHeader": request.value(forHTTPHeaderField: "X-Config") ?? "<missing>",
                    "clashHeader": request.value(forHTTPHeaderField: "X-Clash") ?? "<missing>",
                    "body": request.httpBody.map { String(decoding: $0, as: UTF8.self) } ?? "<missing>",
                    "hasStream": String(request.httpBodyStream != nil),
                    "sameTask": String(protocolInstance.task != nil && protocolInstance.task === expectedTask)]
        }

        func admissions() -> [Int] {
            lock.lock()
            defer { lock.unlock() }
            return [requestChecks, taskChecks]
        }
    }


    override class func canInit(with request: URLRequest) -> Bool {

        guard request.url?.scheme == "nashi-session-fixture" else { return false }
        facts.count(task: false)
        return true
    }

    override class func canInit(with task: URLSessionTask) -> Bool {
        guard task.currentRequest?.url?.scheme == "nashi-session-fixture" else { return false }
        facts.count(task: true)
        return true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let client else { return }
        if url.path == "/error" {
            client.urlProtocol(self, didFailWithError: NSError(
                domain: "NashiSessionProbeError", code: 71, userInfo: ["fixture": "protocol"]))
            return
        }

        if url.path == "/inspect" {
            let facts = Self.facts.inspect(self)
            let payload = ("config=" + facts["configHeader"]! + ";clash=" + facts["clashHeader"]! +
                           ";body=" + facts["body"]! + ";stream=" + facts["hasStream"]! +
                           ";sameTask=" + facts["sameTask"]!)
            client.urlProtocol(self, didReceive: Self.response, cacheStoragePolicy: .notAllowed)
            client.urlProtocol(self, didLoad: Data(payload.utf8))
            client.urlProtocolDidFinishLoading(self)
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
    config.protocolClasses = [SessionProtocol_handler_response_identity.self]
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

func probe_Foundation_URLSession_handler_response_identity(_ r: Recorder) {
    let session = URLSession(configuration: configuration())
    defer { session.invalidateAndCancel() }
    let complete = DispatchSemaphore(value: 0)
    let task = session.dataTask(with: fixtureURL("/inspect")) { _, response, error in
        r.record("sameResponse", response === SessionProtocol_handler_response_identity.response)
        recordError(error, r)
        complete.signal()
    }
    SessionProtocol_handler_response_identity.facts.expect(task)
    defer { SessionProtocol_handler_response_identity.facts.expect(nil) }
    task.resume()
    waitFor(complete)
    r.record("sameTaskResponse", task.response === SessionProtocol_handler_response_identity.response)
}
