// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Foundation/URLSession (docs/spec/Foundation/URLSession.md), from
// https://developer.apple.com/documentation/foundation/urlsession and the pages of its members.

import ObjectiveC
import FoundationEssentials
import Dispatch
internal import Synchronization
internal import NashiRuntime

@objc(NSURLSession)
open class URLSession: NSObject, @unchecked Sendable {
    public typealias ResponseDisposition = __NSURLSessionResponseDisposition
    public typealias AuthChallengeDisposition = __NSURLSessionAuthChallengeDisposition
    public typealias DelayedRequestDisposition = __NSURLSessionDelayedRequestDisposition

    private struct Registry {
        var nextIdentifier = 1
        var live: [Int: WeakSessionTask] = [:]
        var active: [Int: URLSessionTask] = [:]
        var invalidating = false
        var deliveredInvalidation = false
        var delegate: (any URLSessionDelegate)?
        var description: String?
    }

    private let registry = Mutex(Registry())
    private let loaderThread = Mutex<ProtocolThread?>(nil)
    internal let work = DispatchQueue(label: "org.nashi.URLSession")
    internal let settings: URLSessionConfiguration
    private let queue: OperationQueue
    private let taskQueries = DispatchQueue(label: "org.nashi.URLSession.taskQueries")
    private let usesSuppliedQueue: Bool
    private let isShared: Bool
    private static let sharedSession = URLSession(configuration: .default, delegate: nil,
                                                  delegateQueue: nil, shared: true)

    open class var shared: URLSession { sharedSession }

    public convenience init(configuration: URLSessionConfiguration) {
        self.init(configuration: configuration, delegate: nil, delegateQueue: nil)
    }

    public convenience init(configuration: URLSessionConfiguration, delegate: (any URLSessionDelegate)?,
                            delegateQueue queue: OperationQueue?) {
        self.init(configuration: configuration, delegate: delegate, delegateQueue: queue, shared: false)
    }

    private init(configuration: URLSessionConfiguration, delegate: (any URLSessionDelegate)?,
                 delegateQueue: OperationQueue?, shared: Bool) {
        settings = configuration.copy(with: nil) as! URLSessionConfiguration
        queue = delegateQueue ?? OperationQueue()
        usesSuppliedQueue = delegateQueue != nil
        isShared = shared
        if delegateQueue == nil { queue.maxConcurrentOperationCount = 1 }
        super.init()
        registry.withLock { $0.delegate = delegate }
    }

    open var configuration: URLSessionConfiguration { settings.copy(with: nil) as! URLSessionConfiguration }
    open var delegate: (any URLSessionDelegate)? { registry.withLock { $0.delegate } }
    open var delegateQueue: OperationQueue { queue }
    open var sessionDescription: String? {
        get { registry.withLock { $0.description } }
        set { registry.withLock { $0.description = newValue } }
    }

    @objc(copyWithZone:)
    internal func copyForZone(_ zone: NSZone?) -> Any { self }

    internal var loadingProtocols: [URLProtocol.Type] {
        if isShared { return URLProtocol.registeredClasses }
        return (settings.protocolClasses ?? []).compactMap { $0 as? URLProtocol.Type }
    }

    internal func callback(_ body: @escaping @Sendable () -> Void) {
        if usesSuppliedQueue {
            queue.addOperation(body)
        } else {
            work.async(execute: body)
        }
    }

    // The worker waits for supplied-queue callbacks to preserve per-task ordering.
    internal func deliver(_ body: @escaping @Sendable () -> Void) {
        if usesSuppliedQueue {
            let operation = BlockOperation(block: body)
            queue.addOperation(operation)
            operation.waitUntilFinished()
        } else {
            body()
        }
    }

    private func make<T: URLSessionTask>(_ task: T, request: URLRequest?,
                                         body: SessionTransfer.Body = .request,
                                         handler: SessionTransfer.Handler? = nil,
                                         delegate: (any URLSessionTaskDelegate)? = nil) -> T {
        task.owner = self
        task.originalRequest = request
        task.status.withLock {
            $0.currentRequest = request
            $0.incremental = handler == nil && !(task is URLSessionDownloadTask)
            $0.delegate = delegate
            if case .invalidUploadResume = body {
                $0.state = .running
                $0.invalidUploadResume = true
            }
            if let header = request?.value(forHTTPHeaderField: "Content-Length"),
               let length = Int64(header), length >= 0 {
                $0.expectedToSend = length
            } else {
                switch body {
                case .request:
                    $0.expectedToSend = request?.httpBody.map { Int64($0.count) }
                        ?? (request?.httpBodyStream == nil ? 0 : NSURLSessionTransferSizeUnknown)
                case .data(let data):
                    $0.expectedToSend = data.map { Int64($0.count) } ?? 0
                case .invalidDownloadResume, .invalidUploadResume:
                    break
                case .file, .streamed:
                    $0.expectedToSend = NSURLSessionTransferSizeUnknown
                }
            }
        }
        task.transfer = SessionTransfer(session: self, body: body, handler: handler)
        registry.withLock {
            precondition(!$0.invalidating, "Cannot create tasks in an invalidated URLSession")
            $0.live = $0.live.filter { $0.value.task != nil }
            task.taskIdentifier = $0.nextIdentifier
            $0.nextIdentifier += 1
            $0.live[task.taskIdentifier] = WeakSessionTask(task)
        }
        (delegate ?? (self.delegate as? any URLSessionTaskDelegate))?.urlSession?(self, didCreateTask: task)
        return task
    }

    /// The thread of this session's protocols, started for the first load.
    internal var protocolThread: ProtocolThread {
        loaderThread.withLock {
            if let thread = $0 { return thread }
            let thread = ProtocolThread()
            $0 = thread
            return thread
        }
    }

    internal func activate(_ task: URLSessionTask) {
        registry.withLock { $0.active[task.taskIdentifier] = task }
    }

    internal func retire(_ task: URLSessionTask) {
        registry.withLock {
            $0.active[task.taskIdentifier] = nil
            $0.live[task.taskIdentifier] = nil
        }
        checkInvalidation()
    }

    private func invalidate(cancel: Bool) {
        guard !isShared else { return }
        let tasks: [URLSessionTask] = registry.withLock {
            $0.invalidating = true
            return cancel ? $0.live.values.compactMap(\.task) : []
        }
        for task in tasks { task.cancel() }
        work.async { self.checkInvalidation() }
    }

    internal func checkInvalidation() {
        let target: (any URLSessionDelegate)? = registry.withLock {
            guard $0.invalidating, !$0.deliveredInvalidation,
                  !$0.live.values.contains(where: { $0.task != nil }) else { return nil }
            $0.deliveredInvalidation = true
            return $0.delegate
        }
        if let target {
            deliver { target.urlSession?(self, didBecomeInvalidWithError: nil) }
            registry.withLock { $0.delegate = nil }
            withExtendedLifetime(target) {}
        }
    }

    // MARK: Data tasks

    open func dataTask(with url: URL) -> URLSessionDataTask {
        dataTask(with: URLRequest(url: url))
    }

    open func dataTask(with request: URLRequest) -> URLSessionDataTask {
        make(URLSessionDataTask(), request: request)
    }

    open func dataTask(with url: URL,
                       completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionDataTask {
        dataTask(with: URLRequest(url: url), completionHandler: completionHandler)
    }

    open func dataTask(with request: URLRequest,
                       completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionDataTask {
        make(URLSessionDataTask(), request: request, handler: .data(completionHandler))
    }

    // MARK: Upload tasks

    open func uploadTask(with request: URLRequest, from bodyData: Data) -> URLSessionUploadTask {
        make(URLSessionUploadTask(), request: request, body: .data(bodyData))
    }

    open func uploadTask(with request: URLRequest, from bodyData: Data?,
                         completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionUploadTask {
        make(URLSessionUploadTask(), request: request, body: .data(bodyData), handler: .data(completionHandler))
    }

    open func uploadTask(with request: URLRequest, fromFile fileURL: URL) -> URLSessionUploadTask {
        make(URLSessionUploadTask(), request: request, body: .file(fileURL))
    }

    open func uploadTask(with request: URLRequest, fromFile fileURL: URL,
                         completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionUploadTask {
        make(URLSessionUploadTask(), request: request, body: .file(fileURL), handler: .data(completionHandler))
    }

    open func uploadTask(withStreamedRequest request: URLRequest) -> URLSessionUploadTask {
        make(URLSessionUploadTask(), request: request, body: .streamed)
    }

    open func uploadTask(withResumeData resumeData: Data) -> URLSessionUploadTask {
        guard resumeData.isEmpty else { nashiUnimplemented("URLSession.uploadTask(withResumeData:)") }
        return make(URLSessionUploadTask(), request: nil, body: .invalidUploadResume)
    }

    open func uploadTask(withResumeData resumeData: Data,
                         completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionUploadTask {
        guard resumeData.isEmpty else { nashiUnimplemented("URLSession.uploadTask(withResumeData:completionHandler:)") }
        return make(URLSessionUploadTask(), request: nil, body: .invalidUploadResume, handler: .data(completionHandler))
    }

    // MARK: Download tasks

    open func downloadTask(with url: URL) -> URLSessionDownloadTask {
        downloadTask(with: URLRequest(url: url))
    }

    open func downloadTask(with request: URLRequest) -> URLSessionDownloadTask {
        make(URLSessionDownloadTask(), request: request)
    }

    open func downloadTask(with url: URL,
                           completionHandler: @escaping @Sendable (URL?, URLResponse?, (any Error)?) -> Void) -> URLSessionDownloadTask {
        downloadTask(with: URLRequest(url: url), completionHandler: completionHandler)
    }

    open func downloadTask(with request: URLRequest,
                           completionHandler: @escaping @Sendable (URL?, URLResponse?, (any Error)?) -> Void) -> URLSessionDownloadTask {
        make(URLSessionDownloadTask(), request: request, handler: .download(completionHandler))
    }

    open func downloadTask(withResumeData resumeData: Data) -> URLSessionDownloadTask {
        guard resumeData.isEmpty else { nashiUnimplemented("URLSession.downloadTask(withResumeData:)") }
        return make(URLSessionDownloadTask(), request: nil, body: .invalidDownloadResume)
    }

    open func downloadTask(withResumeData resumeData: Data,
                           completionHandler: @escaping @Sendable (URL?, URLResponse?, (any Error)?) -> Void) -> URLSessionDownloadTask {
        guard resumeData.isEmpty else { nashiUnimplemented("URLSession.downloadTask(withResumeData:completionHandler:)") }
        return make(URLSessionDownloadTask(), request: nil, body: .invalidDownloadResume, handler: .download(completionHandler))
    }

    // MARK: Managing the session

    open func finishTasksAndInvalidate() {
        invalidate(cancel: false)
    }

    open func invalidateAndCancel() {
        invalidate(cancel: true)
    }

    open func flush(completionHandler: @escaping @Sendable () -> Void) {
        callback(completionHandler)
    }

    open func reset(completionHandler: @escaping @Sendable () -> Void) {
        callback {
            self.settings.urlCache?.removeAllCachedResponses()
            if let storage = self.settings.httpCookieStorage {
                for cookie in storage.cookies ?? [] { storage.deleteCookie(cookie) }
            }
            completionHandler()
        }
    }

    open func getTasksWithCompletionHandler(
        _ completionHandler: @escaping @Sendable ([URLSessionDataTask], [URLSessionUploadTask], [URLSessionDownloadTask]) -> Void) {
        getAllTasks { tasks in
            completionHandler(tasks.compactMap { $0 is URLSessionUploadTask ? nil : $0 as? URLSessionDataTask },
                              tasks.compactMap { $0 as? URLSessionUploadTask },
                              tasks.compactMap { $0 as? URLSessionDownloadTask })
        }
    }

    open func getAllTasks(completionHandler: @escaping @Sendable ([URLSessionTask]) -> Void) {
        let enumerate: @Sendable () -> Void = {
            let tasks = self.registry.withLock { $0.active.values.sorted { $0.taskIdentifier < $1.taskIdentifier } }
            completionHandler(tasks.filter { $0.state != .completed && $0.state != .canceling })
        }
        // Task enumeration can complete while the transfer worker is inside URLProtocol.
        if usesSuppliedQueue {
            queue.addOperation(enumerate)
        } else {
            taskQueries.async(execute: enumerate)
        }
    }
}

extension URLSession {
    public func flush() async {
        await withCheckedContinuation { continuation in flush { continuation.resume() } }
    }

    public func reset() async {
        await withCheckedContinuation { continuation in reset { continuation.resume() } }
    }

    public var tasks: ([URLSessionDataTask], [URLSessionUploadTask], [URLSessionDownloadTask]) {
        get async {
            await withCheckedContinuation { continuation in
                getTasksWithCompletionHandler { continuation.resume(returning: ($0, $1, $2)) }
            }
        }
    }

    public var allTasks: [URLSessionTask] {
        get async { await withCheckedContinuation { continuation in getAllTasks { continuation.resume(returning: $0) } } }
    }

    // MARK: Asynchronous transfers

    public func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await data(for: request, delegate: nil)
    }

    public func data(from url: URL) async throws -> (Data, URLResponse) {
        try await data(from: url, delegate: nil)
    }

    public func data(for request: URLRequest,
                     delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (Data, URLResponse) {
        try await transferValue { completion in
            self.make(URLSessionDataTask(), request: request, handler: .data(completion), delegate: delegate)
        }
    }

    public func data(from url: URL, delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (Data, URLResponse) {
        try await data(for: URLRequest(url: url), delegate: delegate)
    }

    public func upload(for request: URLRequest, from bodyData: Data) async throws -> (Data, URLResponse) {
        try await upload(for: request, from: bodyData, delegate: nil)
    }

    public func upload(for request: URLRequest, fromFile fileURL: URL) async throws -> (Data, URLResponse) {
        try await upload(for: request, fromFile: fileURL, delegate: nil)
    }

    public func upload(for request: URLRequest, from bodyData: Data,
                       delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (Data, URLResponse) {
        try await transferValue { completion in
            self.make(URLSessionUploadTask(), request: request, body: .data(bodyData),
                      handler: .data(completion), delegate: delegate)
        }
    }

    public func upload(for request: URLRequest, fromFile fileURL: URL,
                       delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (Data, URLResponse) {
        try await transferValue { completion in
            self.make(URLSessionUploadTask(), request: request, body: .file(fileURL),
                      handler: .data(completion), delegate: delegate)
        }
    }

    public func download(for request: URLRequest,
                         delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (URL, URLResponse) {
        try await transferValue { completion in
            self.make(URLSessionDownloadTask(), request: request, handler: .download(completion, keepFile: true), delegate: delegate)
        }
    }

    public func download(from url: URL, delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (URL, URLResponse) {
        try await download(for: URLRequest(url: url), delegate: delegate)
    }

    public func download(resumeFrom resumeData: Data,
                         delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (URL, URLResponse) {
        guard resumeData.isEmpty else { nashiUnimplemented("URLSession.download(resumeFrom:delegate:)") }
        return try await transferValue { completion in
            self.make(URLSessionDownloadTask(), request: nil, body: .invalidDownloadResume,
                      handler: .download(completion, keepFile: true), delegate: delegate)
        }
    }
}

private final class WeakSessionTask {
    weak var task: URLSessionTask?
    init(_ task: URLSessionTask) { self.task = task }
}

private final class AsyncSessionTransfer: Sendable {
    private struct State {
        var task: URLSessionTask?
        var cancelled = false
    }
    private let state = Mutex(State())

    func start(_ task: URLSessionTask) {
        let cancelled = state.withLock {
            $0.task = task
            return $0.cancelled
        }
        if cancelled { task.cancel() }
        else { task.resume() }
    }

    func cancel() {
        let task = state.withLock {
            $0.cancelled = true
            return $0.task
        }
        task?.cancel()
    }
}

private func transferValue<Value: Sendable>(
    _ makeTask: (@escaping @Sendable (Value?, URLResponse?, (any Error)?) -> Void) -> URLSessionTask
) async throws -> (Value, URLResponse) {
    let transfer = AsyncSessionTransfer()
    return try await withTaskCancellationHandler {
        try await withCheckedThrowingContinuation { continuation in
            let task = makeTask { value, response, error in
                if let error { continuation.resume(throwing: error) }
                else if let value, let response { continuation.resume(returning: (value, response)) }
                else { continuation.resume(throwing: URLError(.badServerResponse)) }
            }
            transfer.start(task)
        }
    } onCancel: {
        transfer.cancel()
    }
}
