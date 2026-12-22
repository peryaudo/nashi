// SPDX-License-Identifier: Apache-2.0
// The delegate protocols of the area Foundation/URLSession (docs/spec/Foundation/URLSession.md), from
// https://developer.apple.com/documentation/foundation/urlsessiondelegate,
// https://developer.apple.com/documentation/foundation/urlsessiontaskdelegate,
// https://developer.apple.com/documentation/foundation/urlsessiondatadelegate,
// https://developer.apple.com/documentation/foundation/urlsessiondownloaddelegate and the pages of
// their members. Each requirement is declared in its completion-handler form (memo, Scope); the
// authentication challenge requirements have the async form too.

import ObjectiveC
import FoundationEssentials

@objc public protocol URLSessionDelegate: NSObjectProtocol, Sendable {
    @objc optional func urlSession(_ session: URLSession, didBecomeInvalidWithError error: (any Error)?)

    @objc(URLSession:didReceiveChallenge:completionHandler:)
    optional func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge,
                             completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void)

    // The two async forms keep inferred selectors (docs/spec/Foundation/URLSessionChallenges.md, Declarations).
    @objc optional func urlSession(_ session: URLSession,
                                   didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?)

    @objc optional func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession)
}

@objc public protocol URLSessionTaskDelegate: URLSessionDelegate {
    @objc optional func urlSession(_ session: URLSession, didCreateTask task: URLSessionTask)

    @objc optional func urlSession(_ session: URLSession, task: URLSessionTask,
                                   willBeginDelayedRequest request: URLRequest,
                                   completionHandler: @escaping @Sendable (URLSession.DelayedRequestDisposition, URLRequest?) -> Void)

    @objc optional func urlSession(_ session: URLSession, taskIsWaitingForConnectivity task: URLSessionTask)

    @objc optional func urlSession(_ session: URLSession, task: URLSessionTask,
                                   willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest,
                                   completionHandler: @escaping @Sendable (URLRequest?) -> Void)

    @objc(URLSession:task:didReceiveChallenge:completionHandler:)
    optional func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge,
                             completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void)

    @objc optional func urlSession(_ session: URLSession, task: URLSessionTask,
                                   didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?)

    @objc optional func urlSession(_ session: URLSession, task: URLSessionTask,
                                   needNewBodyStream completionHandler: @escaping @Sendable (InputStream?) -> Void)

    @objc optional func urlSession(_ session: URLSession, task: URLSessionTask, needNewBodyStreamFrom offset: Int64,
                                   completionHandler: @escaping @Sendable (InputStream?) -> Void)

    @objc optional func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64,
                                   totalBytesSent: Int64, totalBytesExpectedToSend: Int64)

    @objc optional func urlSession(_ session: URLSession, task: URLSessionTask,
                                   didReceiveInformationalResponse response: HTTPURLResponse)

    @objc optional func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?)
}

@objc public protocol URLSessionDataDelegate: URLSessionTaskDelegate {
    @objc optional func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                                   completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void)

    @objc optional func urlSession(_ session: URLSession, dataTask: URLSessionDataTask,
                                   didBecome downloadTask: URLSessionDownloadTask)

    @objc optional func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data)

    @objc optional func urlSession(_ session: URLSession, dataTask: URLSessionDataTask,
                                   willCacheResponse proposedResponse: CachedURLResponse,
                                   completionHandler: @escaping @Sendable (CachedURLResponse?) -> Void)
}

@objc public protocol URLSessionDownloadDelegate: URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL)

    @objc optional func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64,
                                   totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64)

    @objc optional func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                                   didResumeAtOffset fileOffset: Int64, expectedTotalBytes: Int64)
}
