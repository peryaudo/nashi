// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Foundation/URLSession (docs/spec/Foundation/URLSession.md), from
// https://developer.apple.com/documentation/foundation/urlsession and the pages of its members.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

// The enumerations list their cases in the order of the documentation pages. Their raw values are
// not documented; the memo records them as open (U-RAW).
@objc(NSURLSession)
open class URLSession: NSObject, @unchecked Sendable {
    @objc(NSURLSessionResponseDisposition)
    public enum ResponseDisposition: Int, Sendable, BitwiseCopyable {
        case cancel
        case allow
        case becomeDownload
        case becomeStream
    }

    @objc(NSURLSessionAuthChallengeDisposition)
    public enum AuthChallengeDisposition: Int, Sendable, BitwiseCopyable {
        case useCredential
        case performDefaultHandling
        case cancelAuthenticationChallenge
        case rejectProtectionSpace
    }

    @objc(NSURLSessionDelayedRequestDisposition)
    public enum DelayedRequestDisposition: Int, Sendable, BitwiseCopyable {
        case cancel
        case continueLoading
        case useNewRequest
    }

    open class var shared: URLSession {
        nashiUnimplemented("URLSession.shared")
    }

    public convenience init(configuration: URLSessionConfiguration) {
        nashiUnimplemented("URLSession.init(configuration:)")
    }

    public convenience init(configuration: URLSessionConfiguration, delegate: (any URLSessionDelegate)?,
                            delegateQueue queue: OperationQueue?) {
        nashiUnimplemented("URLSession.init(configuration:delegate:delegateQueue:)")
    }

    open var configuration: URLSessionConfiguration {
        nashiUnimplemented("URLSession.configuration")
    }

    open var delegate: (any URLSessionDelegate)? {
        nashiUnimplemented("URLSession.delegate")
    }

    open var delegateQueue: OperationQueue {
        nashiUnimplemented("URLSession.delegateQueue")
    }

    open var sessionDescription: String? {
        get { nashiUnimplemented("URLSession.sessionDescription") }
        set { nashiUnimplemented("URLSession.sessionDescription") }
    }

    // MARK: Data tasks

    open func dataTask(with url: URL) -> URLSessionDataTask {
        nashiUnimplemented("URLSession.dataTask(with:)")
    }

    open func dataTask(with request: URLRequest) -> URLSessionDataTask {
        nashiUnimplemented("URLSession.dataTask(with:)")
    }

    open func dataTask(with url: URL,
                       completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionDataTask {
        nashiUnimplemented("URLSession.dataTask(with:completionHandler:)")
    }

    open func dataTask(with request: URLRequest,
                       completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionDataTask {
        nashiUnimplemented("URLSession.dataTask(with:completionHandler:)")
    }

    // MARK: Upload tasks

    open func uploadTask(with request: URLRequest, from bodyData: Data) -> URLSessionUploadTask {
        nashiUnimplemented("URLSession.uploadTask(with:from:)")
    }

    open func uploadTask(with request: URLRequest, from bodyData: Data?,
                         completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionUploadTask {
        nashiUnimplemented("URLSession.uploadTask(with:from:completionHandler:)")
    }

    open func uploadTask(with request: URLRequest, fromFile fileURL: URL) -> URLSessionUploadTask {
        nashiUnimplemented("URLSession.uploadTask(with:fromFile:)")
    }

    open func uploadTask(with request: URLRequest, fromFile fileURL: URL,
                         completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionUploadTask {
        nashiUnimplemented("URLSession.uploadTask(with:fromFile:completionHandler:)")
    }

    open func uploadTask(withStreamedRequest request: URLRequest) -> URLSessionUploadTask {
        nashiUnimplemented("URLSession.uploadTask(withStreamedRequest:)")
    }

    open func uploadTask(withResumeData resumeData: Data) -> URLSessionUploadTask {
        nashiUnimplemented("URLSession.uploadTask(withResumeData:)")
    }

    open func uploadTask(withResumeData resumeData: Data,
                         completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionUploadTask {
        nashiUnimplemented("URLSession.uploadTask(withResumeData:completionHandler:)")
    }

    // MARK: Download tasks

    open func downloadTask(with url: URL) -> URLSessionDownloadTask {
        nashiUnimplemented("URLSession.downloadTask(with:)")
    }

    open func downloadTask(with request: URLRequest) -> URLSessionDownloadTask {
        nashiUnimplemented("URLSession.downloadTask(with:)")
    }

    open func downloadTask(with url: URL,
                           completionHandler: @escaping @Sendable (URL?, URLResponse?, (any Error)?) -> Void) -> URLSessionDownloadTask {
        nashiUnimplemented("URLSession.downloadTask(with:completionHandler:)")
    }

    open func downloadTask(with request: URLRequest,
                           completionHandler: @escaping @Sendable (URL?, URLResponse?, (any Error)?) -> Void) -> URLSessionDownloadTask {
        nashiUnimplemented("URLSession.downloadTask(with:completionHandler:)")
    }

    open func downloadTask(withResumeData resumeData: Data) -> URLSessionDownloadTask {
        nashiUnimplemented("URLSession.downloadTask(withResumeData:)")
    }

    open func downloadTask(withResumeData resumeData: Data,
                           completionHandler: @escaping @Sendable (URL?, URLResponse?, (any Error)?) -> Void) -> URLSessionDownloadTask {
        nashiUnimplemented("URLSession.downloadTask(withResumeData:completionHandler:)")
    }

    // MARK: Managing the session

    open func finishTasksAndInvalidate() {
        nashiUnimplemented("URLSession.finishTasksAndInvalidate()")
    }

    open func invalidateAndCancel() {
        nashiUnimplemented("URLSession.invalidateAndCancel()")
    }

    open func flush(completionHandler: @escaping @Sendable () -> Void) {
        nashiUnimplemented("URLSession.flush(completionHandler:)")
    }

    open func reset(completionHandler: @escaping @Sendable () -> Void) {
        nashiUnimplemented("URLSession.reset(completionHandler:)")
    }

    open func getTasksWithCompletionHandler(
        _ completionHandler: @escaping @Sendable ([URLSessionDataTask], [URLSessionUploadTask], [URLSessionDownloadTask]) -> Void) {
        nashiUnimplemented("URLSession.getTasksWithCompletionHandler(_:)")
    }

    open func getAllTasks(completionHandler: @escaping @Sendable ([URLSessionTask]) -> Void) {
        nashiUnimplemented("URLSession.getAllTasks(completionHandler:)")
    }
}

extension URLSession {
    public func flush() async {
        nashiUnimplemented("URLSession.flush()")
    }

    public func reset() async {
        nashiUnimplemented("URLSession.reset()")
    }

    public var tasks: ([URLSessionDataTask], [URLSessionUploadTask], [URLSessionDownloadTask]) {
        get async { nashiUnimplemented("URLSession.tasks") }
    }

    public var allTasks: [URLSessionTask] {
        get async { nashiUnimplemented("URLSession.allTasks") }
    }

    // MARK: Asynchronous transfers

    public func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        nashiUnimplemented("URLSession.data(for:)")
    }

    public func data(from url: URL) async throws -> (Data, URLResponse) {
        nashiUnimplemented("URLSession.data(from:)")
    }

    public func data(for request: URLRequest,
                     delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (Data, URLResponse) {
        nashiUnimplemented("URLSession.data(for:delegate:)")
    }

    public func data(from url: URL, delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (Data, URLResponse) {
        nashiUnimplemented("URLSession.data(from:delegate:)")
    }

    public func upload(for request: URLRequest, from bodyData: Data) async throws -> (Data, URLResponse) {
        nashiUnimplemented("URLSession.upload(for:from:)")
    }

    public func upload(for request: URLRequest, fromFile fileURL: URL) async throws -> (Data, URLResponse) {
        nashiUnimplemented("URLSession.upload(for:fromFile:)")
    }

    public func upload(for request: URLRequest, from bodyData: Data,
                       delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (Data, URLResponse) {
        nashiUnimplemented("URLSession.upload(for:from:delegate:)")
    }

    public func upload(for request: URLRequest, fromFile fileURL: URL,
                       delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (Data, URLResponse) {
        nashiUnimplemented("URLSession.upload(for:fromFile:delegate:)")
    }

    public func download(for request: URLRequest,
                         delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (URL, URLResponse) {
        nashiUnimplemented("URLSession.download(for:delegate:)")
    }

    public func download(from url: URL, delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (URL, URLResponse) {
        nashiUnimplemented("URLSession.download(from:delegate:)")
    }

    public func download(resumeFrom resumeData: Data,
                         delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (URL, URLResponse) {
        nashiUnimplemented("URLSession.download(resumeFrom:delegate:)")
    }
}
