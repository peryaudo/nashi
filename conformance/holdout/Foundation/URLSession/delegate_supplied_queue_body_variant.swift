// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

import Dispatch

private final class SessionProtocol_delegate_supplied_queue_body_variant: URLProtocol, @unchecked Sendable {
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
    config.protocolClasses = [SessionProtocol_delegate_supplied_queue_body_variant.self]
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

    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        add("sessionChallenge", session)
        completionHandler(.performDefaultHandling, nil)
    }

    func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) {
        add("finishedBackgroundEvents", session)
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didResumeAtOffset fileOffset: Int64, expectedTotalBytes: Int64) {
        add("downloadResume:" + String(fileOffset), session, downloadTask)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        add("taskChallenge", session, task)
        completionHandler(.performDefaultHandling, nil)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didReceiveInformationalResponse response: HTTPURLResponse) {
        add("informationalResponse", session, task)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, needNewBodyStreamFrom offset: Int64, completionHandler: @escaping @Sendable (InputStream?) -> Void) {
        add("bodyStreamOffset:" + String(offset), session, task)
        completionHandler(nil)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, willBeginDelayedRequest request: URLRequest, completionHandler: @escaping @Sendable (URLSession.DelayedRequestDisposition, URLRequest?) -> Void) {
        add("delayedRequest", session, task)
        completionHandler(.continueLoading, nil)
    }

    func urlSession(_ session: URLSession, taskIsWaitingForConnectivity task: URLSessionTask) {
        add("waitingForConnectivity", session, task)
    }

    func urlSession(_ session: URLSession, didBecomeInvalidWithError error: (any Error)?) {
        add("invalidate", session)
        recordError(error, recorder, prefix: "invalidation")
        invalidated.signal()
    }
}

func probe_Foundation_URLSession_delegate_supplied_queue_body_variant(_ r: Recorder) {
    let observer = Observer(r)
    let config = configuration()
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let session = URLSession(configuration: config, delegate: observer, delegateQueue: queue)
    r.record("queueWidth", session.delegateQueue.maxConcurrentOperationCount)
    let task = session.dataTask(with: fixtureURL("/xyz"))
    r.record("initialState", task.state.rawValue)
    task.resume()
    waitFor(observer.completed)
    r.record("finalState", task.state.rawValue)
    observer.recordEvents()
    session.invalidateAndCancel()
    waitFor(observer.invalidated)
}
