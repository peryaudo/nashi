// SPDX-License-Identifier: Apache-2.0
// The declarations of the task classes for the area Foundation/URLSession
// (docs/spec/Foundation/URLSession.md), from https://developer.apple.com/documentation/foundation/urlsessiontask,
// its subclasses' pages and the pages of their members. URLSessionTask.State lists its cases in the
// order of its documentation page; the raw values are not documented (memo, U-RAW).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public var NSURLSessionTransferSizeUnknown: Int64 {
    nashiUnimplemented("NSURLSessionTransferSizeUnknown")
}

@objc(NSURLSessionTask)
open class URLSessionTask: NSObject, NSCopying, @unchecked Sendable {
    @objc(NSURLSessionTaskState)
    public enum State: Int, Sendable, BitwiseCopyable {
        case running
        case suspended
        case canceling
        case completed
    }

    public static var defaultPriority: Float {
        nashiUnimplemented("URLSessionTask.defaultPriority")
    }

    public static var lowPriority: Float {
        nashiUnimplemented("URLSessionTask.lowPriority")
    }

    public static var highPriority: Float {
        nashiUnimplemented("URLSessionTask.highPriority")
    }

    open var taskIdentifier: Int {
        nashiUnimplemented("URLSessionTask.taskIdentifier")
    }

    open var originalRequest: URLRequest? {
        nashiUnimplemented("URLSessionTask.originalRequest")
    }

    open var currentRequest: URLRequest? {
        nashiUnimplemented("URLSessionTask.currentRequest")
    }

    open var response: URLResponse? {
        nashiUnimplemented("URLSessionTask.response")
    }

    open var delegate: (any URLSessionTaskDelegate)? {
        get { nashiUnimplemented("URLSessionTask.delegate") }
        set { nashiUnimplemented("URLSessionTask.delegate") }
    }

    open var countOfBytesReceived: Int64 {
        nashiUnimplemented("URLSessionTask.countOfBytesReceived")
    }

    open var countOfBytesSent: Int64 {
        nashiUnimplemented("URLSessionTask.countOfBytesSent")
    }

    open var countOfBytesExpectedToSend: Int64 {
        nashiUnimplemented("URLSessionTask.countOfBytesExpectedToSend")
    }

    open var countOfBytesExpectedToReceive: Int64 {
        nashiUnimplemented("URLSessionTask.countOfBytesExpectedToReceive")
    }

    open var countOfBytesClientExpectsToSend: Int64 {
        get { nashiUnimplemented("URLSessionTask.countOfBytesClientExpectsToSend") }
        set { nashiUnimplemented("URLSessionTask.countOfBytesClientExpectsToSend") }
    }

    open var countOfBytesClientExpectsToReceive: Int64 {
        get { nashiUnimplemented("URLSessionTask.countOfBytesClientExpectsToReceive") }
        set { nashiUnimplemented("URLSessionTask.countOfBytesClientExpectsToReceive") }
    }

    open var earliestBeginDate: Date? {
        get { nashiUnimplemented("URLSessionTask.earliestBeginDate") }
        set { nashiUnimplemented("URLSessionTask.earliestBeginDate") }
    }

    open var taskDescription: String? {
        get { nashiUnimplemented("URLSessionTask.taskDescription") }
        set { nashiUnimplemented("URLSessionTask.taskDescription") }
    }

    open var state: URLSessionTask.State {
        nashiUnimplemented("URLSessionTask.state")
    }

    open var error: (any Error)? {
        nashiUnimplemented("URLSessionTask.error")
    }

    open var priority: Float {
        get { nashiUnimplemented("URLSessionTask.priority") }
        set { nashiUnimplemented("URLSessionTask.priority") }
    }

    open var prefersIncrementalDelivery: Bool {
        get { nashiUnimplemented("URLSessionTask.prefersIncrementalDelivery") }
        set { nashiUnimplemented("URLSessionTask.prefersIncrementalDelivery") }
    }

    open func cancel() {
        nashiUnimplemented("URLSessionTask.cancel()")
    }

    open func resume() {
        nashiUnimplemented("URLSessionTask.resume()")
    }

    open func suspend() {
        nashiUnimplemented("URLSessionTask.suspend()")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("URLSessionTask.copy(with:)")
    }
}

@objc(NSURLSessionDataTask)
open class URLSessionDataTask: URLSessionTask {}

@objc(NSURLSessionUploadTask)
open class URLSessionUploadTask: URLSessionDataTask {
    open func cancel(byProducingResumeData completionHandler: @escaping @Sendable (Data?) -> Void) {
        nashiUnimplemented("URLSessionUploadTask.cancel(byProducingResumeData:)")
    }
}

extension URLSessionUploadTask {
    public func cancelByProducingResumeData() async -> Data? {
        nashiUnimplemented("URLSessionUploadTask.cancelByProducingResumeData()")
    }
}

@objc(NSURLSessionDownloadTask)
open class URLSessionDownloadTask: URLSessionTask {
    open func cancel(byProducingResumeData completionHandler: @escaping @Sendable (Data?) -> Void) {
        nashiUnimplemented("URLSessionDownloadTask.cancel(byProducingResumeData:)")
    }
}

extension URLSessionDownloadTask {
    public func cancelByProducingResumeData() async -> Data? {
        nashiUnimplemented("URLSessionDownloadTask.cancelByProducingResumeData()")
    }
}
