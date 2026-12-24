// SPDX-License-Identifier: Apache-2.0
// The declarations of the task classes for the area Foundation/URLSession
// (docs/spec/Foundation/URLSession.md), from https://developer.apple.com/documentation/foundation/urlsessiontask,
// its subclasses' pages and the pages of their members.

import ObjectiveC
import FoundationEssentials
internal import Synchronization
internal import NashiRuntime

// docs/spec/Foundation/URLSession.md U2 records the unknown-size sentinel.
public var NSURLSessionTransferSizeUnknown: Int64 { -1 }

@objc(NSURLSessionTask)
open class URLSessionTask: NSObject, NSCopying, ProgressReporting, @unchecked Sendable {
    public typealias State = __NSURLSessionTaskState

    // docs/spec/Foundation/URLSession.md U2 records the default priority.
    public static var defaultPriority: Float { 0.5 }
    // docs/spec/Foundation/URLSession.md U2 records the low priority.
    public static var lowPriority: Float { 0.25 }
    // docs/spec/Foundation/URLSession.md U2 records the high priority.
    public static var highPriority: Float { 0.75 }

    internal struct Status {
        var currentRequest: URLRequest?
        var response: URLResponse?
        var delegate: (any URLSessionTaskDelegate)?
        var received: Int64 = 0
        var sent: Int64 = 0
        var expectedToSend: Int64 = 0
        var state: State = .suspended
        var error: (any Error)?
        var suspensionCount = 1
        var started = false
        var invalidUploadResume = false
        var awaitingResponseDisposition = false
        var clientExpectsToSend: Int64 = -1
        var clientExpectsToReceive: Int64 = -1
        var earliestBeginDate: Date?
        var taskDescription: String?
        var priority: Float = URLSessionTask.defaultPriority
        var incremental = true
        var deliveries: Int64 = 0
        var transferred = false
        var cancelRequested = false
        var paused = false
    }

    internal let status = Mutex(Status())
    internal var owner: URLSession?
    internal var transfer: SessionTransfer?
    private let storedProgress = Mutex<URLSessionTaskProgress?>(nil)

    open internal(set) var taskIdentifier = 0
    open internal(set) var originalRequest: URLRequest?
    open var currentRequest: URLRequest? { status.withLock { $0.currentRequest } }
    open var response: URLResponse? { status.withLock { $0.response } }
    open var countOfBytesReceived: Int64 { status.withLock { $0.received } }
    // Custom protocol transfers record zero bytes sent (docs/spec/Foundation/URLSession.md U21).
    open var countOfBytesSent: Int64 { status.withLock { $0.sent } }
    open var countOfBytesExpectedToSend: Int64 { status.withLock { $0.expectedToSend } }
    open var countOfBytesExpectedToReceive: Int64 { response?.expectedContentLength ?? 0 }
    open var state: State { status.withLock { $0.state } }
    open var error: (any Error)? { status.withLock { $0.error } }
    // No lock is held while Progress is called: its setters and a parent run observers.
    @available(*, noasync)
    private func makeProgress() -> URLSessionTaskProgress {
        if let made = storedProgress.withLock({ $0 }) { return made }
        let made = URLSessionTaskProgress(self)
        made.update(status.withLock { $0 })
        let kept = storedProgress.withLock { stored in
            if let stored { return stored }
            stored = made
            return made
        }
        guard kept === made else { return kept }
        made.joinCurrent()
        let state = status.withLock { $0 }
        if state.cancelRequested { made.taskCancelled() }
        if state.paused { made.taskSuspended() }
        // The transfer may have moved on before the progress was there to be told.
        owner?.work.async { self.updateProgress() }
        return made
    }

    open var progress: Progress { makeProgress() }

    /// Called on the session's work queue only.
    internal func updateProgress() {
        storedProgress.withLock { $0 }?.update(status.withLock { $0 })
    }

    open var priority: Float {
        get { status.withLock { $0.priority } }
        set {
            guard newValue.isNaN || (0...1).contains(newValue) else { return }
            status.withLock { $0.priority = newValue }
        }
    }

    open var delegate: (any URLSessionTaskDelegate)? {
        get { status.withLock { $0.delegate } }
        set { status.withLock { $0.delegate = newValue } }
    }

    open var countOfBytesClientExpectsToSend: Int64 {
        get { status.withLock { $0.clientExpectsToSend } }
        set { status.withLock { $0.clientExpectsToSend = newValue } }
    }

    open var countOfBytesClientExpectsToReceive: Int64 {
        get { status.withLock { $0.clientExpectsToReceive } }
        set { status.withLock { $0.clientExpectsToReceive = newValue } }
    }

    open var earliestBeginDate: Date? {
        get { status.withLock { $0.earliestBeginDate } }
        set { status.withLock { $0.earliestBeginDate = newValue } }
    }

    open var taskDescription: String? {
        get { status.withLock { $0.taskDescription } }
        set { status.withLock { $0.taskDescription = newValue } }
    }

    open var prefersIncrementalDelivery: Bool {
        get { status.withLock { $0.incremental } }
        set { status.withLock { $0.incremental = newValue } }
    }

    deinit {
        if let owner { owner.work.async { owner.checkInvalidation() } }
    }

    open func resume() {
        guard let owner, let transfer else { return }
        let shouldResume = status.withLock { value in
            guard value.state == .suspended, value.suspensionCount > 0 else { return false }
            value.suspensionCount -= 1
            guard value.suspensionCount == 0 else { return false }
            let knowsResponseLength = value.response.map { $0.expectedContentLength >= 0 } ?? false
            if (!value.started || knowsResponseLength) && !value.awaitingResponseDisposition { value.state = .running }
            value.paused = false
            return true
        }
        if shouldResume {
            storedProgress.withLock { $0 }?.taskResumed()
            owner.work.async { transfer.resume(self) }
        }
    }

    open func suspend() {
        if suspendTransfer() { storedProgress.withLock { $0 }?.taskSuspended() }
    }

    @discardableResult
    internal func suspendTransfer() -> Bool {
        status.withLock {
            guard !$0.invalidUploadResume, $0.state == .running || $0.state == .suspended else { return false }
            $0.suspensionCount += 1
            $0.state = .suspended
            $0.paused = true
            return true
        }
    }

    open func cancel() {
        if cancelTransfer() { storedProgress.withLock { $0 }?.taskCancelled() }
    }

    @discardableResult
    internal func cancelTransfer() -> Bool {
        guard let owner, let transfer else { return false }
        let shouldCancel = status.withLock {
            guard !$0.invalidUploadResume, $0.state != .completed && $0.state != .canceling else { return false }
            $0.state = .canceling
            $0.cancelRequested = true
            return true
        }
        if shouldCancel { owner.work.async { transfer.cancel(self) } }
        return shouldCancel
    }

    // A resumed progress leaves its task running, also while no response has arrived
    // (the probe progress_pause_and_resume).
    internal func resumeFromProgress() {
        resume()
        owner?.work.async {
            self.status.withLock {
                if $0.started && $0.suspensionCount == 0 && $0.state == .suspended
                    && !$0.awaitingResponseDisposition { $0.state = .running }
            }
        }
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open override var description: String {
        "Task <\(taskIdentifier)>"
    }
}

@objc(NSURLSessionDataTask)
open class URLSessionDataTask: URLSessionTask, @unchecked Sendable {}

@objc(NSURLSessionUploadTask)
open class URLSessionUploadTask: URLSessionDataTask, @unchecked Sendable {
    open func cancel(byProducingResumeData completionHandler: @escaping @Sendable (Data?) -> Void) {
        cancel()
        owner?.callback { completionHandler(nil) }
    }
}

extension URLSessionUploadTask {
    public func cancelByProducingResumeData() async -> Data? {
        await withCheckedContinuation { continuation in
            cancel { continuation.resume(returning: $0) }
        }
    }
}

@objc(NSURLSessionDownloadTask)
open class URLSessionDownloadTask: URLSessionTask, @unchecked Sendable {
    open func cancel(byProducingResumeData completionHandler: @escaping @Sendable (Data?) -> Void) {
        cancel()
        owner?.callback { completionHandler(nil) }
    }
}

extension URLSessionDownloadTask {
    public func cancelByProducingResumeData() async -> Data? {
        await withCheckedContinuation { continuation in
            cancel { continuation.resume(returning: $0) }
        }
    }
}
