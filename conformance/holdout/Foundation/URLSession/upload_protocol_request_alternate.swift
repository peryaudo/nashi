// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

import Dispatch

private final class SessionProtocol_upload_protocol_request_alternate: URLProtocol, @unchecked Sendable {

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
    config.protocolClasses = [SessionProtocol_upload_protocol_request_alternate.self]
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

private final class Observer: NSObject, URLSessionDataDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    let completed = DispatchSemaphore(value: 0)
    let invalidated = DispatchSemaphore(value: 0)
    let recorder: Recorder
    let disposition: URLSession.ResponseDisposition
    let followRedirect: Bool
    private let lock = NSLock()
    private var events: [String] = []
    private var states: [Int] = []
    private var queueMatches: [Bool] = []
    private var mainThread: [Bool] = []
    private var downloadLocation: URL?

    init(_ recorder: Recorder, disposition: URLSession.ResponseDisposition = .allow, followRedirect: Bool = true) {
        self.recorder = recorder
        self.disposition = disposition
        self.followRedirect = followRedirect
    }

    func add(_ event: String, _ session: URLSession, _ task: URLSessionTask? = nil) {
        lock.lock()
        defer { lock.unlock() }
        events.append(event)
        states.append(task?.state.rawValue ?? -1)
        queueMatches.append(OperationQueue.current === session.delegateQueue)
        mainThread.append(Thread.isMainThread)
    }

    func recordEvents() {
        lock.lock()
        defer { lock.unlock() }
        recorder.record("events", events)
        recorder.record("callbackStates", states)
        recorder.record("delegateQueueMatches", queueMatches)
        recorder.record("callbackOnMainThread", mainThread)
    }

    func urlSession(_ session: URLSession, didCreateTask task: URLSessionTask) {
        add("create", session, task)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                    completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void) {
        add("response", session, dataTask)
        recorder.record("responseStatus", (response as? HTTPURLResponse)?.statusCode)
        completionHandler(disposition)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        add("data:" + String(decoding: data, as: UTF8.self), session, dataTask)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, willCacheResponse response: CachedURLResponse,
                    completionHandler: @escaping @Sendable (CachedURLResponse?) -> Void) {
        add("cache", session, dataTask)
        completionHandler(response)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didBecome downloadTask: URLSessionDownloadTask) {
        add("becomeDownload", session, dataTask)
        let converted: URLSessionTask = downloadTask
        recorder.record("convertedIsDownload", converted is URLSessionDownloadTask)
        recorder.record("convertedIdentifier", downloadTask.taskIdentifier)
        recorder.record("originalIdentifier", dataTask.taskIdentifier)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64,
                    totalBytesSent: Int64, totalBytesExpectedToSend: Int64) {
        add("sent:" + String(bytesSent) + "/" + String(totalBytesSent) + "/" + String(totalBytesExpectedToSend),
            session, task)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, needNewBodyStream completionHandler: @escaping @Sendable (InputStream?) -> Void) {
        add("bodyStream", session, task)
        completionHandler(InputStream(data: Data([1, 2, 3])))
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping @Sendable (URLRequest?) -> Void) {
        add("redirect", session, task)
        completionHandler(followRedirect ? request : nil)
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64,
                    totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        add("write:" + String(bytesWritten) + "/" + String(totalBytesWritten) + "/" + String(totalBytesExpectedToWrite),
            session, downloadTask)
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        add("download", session, downloadTask)
        downloadLocation = location
        recorder.record("fileExistsDuring", FileManager.default.fileExists(atPath: location.path))
        recorder.record("fileExtension", location.pathExtension)
        recorder.record("fileBody", (try? Data(contentsOf: location)).map { String(decoding: $0, as: UTF8.self) })
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        add("complete", session, task)
        recorder.record("completionIdentifier", task.taskIdentifier)
        recordError(error, recorder)
        if let location = downloadLocation {
            recorder.record("fileExistsAfterDownloadCallback", FileManager.default.fileExists(atPath: location.path))
        }
        completed.signal()
    }

    func urlSession(_ session: URLSession, didBecomeInvalidWithError error: (any Error)?) {
        add("invalidate", session)
        recordError(error, recorder, prefix: "invalidation")
        invalidated.signal()
    }
}

func probe_Foundation_URLSession_upload_protocol_request_alternate(_ r: Recorder) {
    let config = configuration()
    config.httpAdditionalHeaders = ["X-Config": "configuration", "X-Clash": "configuration"]
    let observer = Observer(r)
    let session = URLSession(configuration: config, delegate: observer, delegateQueue: nil)
    var request = URLRequest(url: fixtureURL("/inspect"))
    request.setValue("request", forHTTPHeaderField: "X-Clash")
    request.httpMethod = "POST"
    let task = session.uploadTask(with: request, from: Data("longer".utf8))
    SessionProtocol_upload_protocol_request_alternate.facts.expect(task)
    defer { SessionProtocol_upload_protocol_request_alternate.facts.expect(nil) }
    task.resume()
    waitFor(observer.completed)
    r.record("admissionCounts", SessionProtocol_upload_protocol_request_alternate.facts.admissions())
    r.record("originalConfigHeader", task.originalRequest?.value(forHTTPHeaderField: "X-Config"))
    r.record("currentConfigHeader", task.currentRequest?.value(forHTTPHeaderField: "X-Config"))
    r.record("sameResponse", task.response === SessionProtocol_upload_protocol_request_alternate.response)
    r.record("sent", task.countOfBytesSent)
    r.record("expectedToSend", task.countOfBytesExpectedToSend)
    observer.recordEvents()
    session.invalidateAndCancel()
    waitFor(observer.invalidated)
}
