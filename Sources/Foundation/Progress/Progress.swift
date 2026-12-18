// SPDX-License-Identifier: Apache-2.0
// The class Progress and the protocol ProgressReporting, declared from
// https://developer.apple.com/documentation/foundation/progress,
// https://developer.apple.com/documentation/foundation/progressreporting and the pages of their
// members (docs/spec/Foundation/Progress.md). The selectors are those of the Objective-C side of
// the same pages. `init(totalUnitCount:)` and `init(totalUnitCount:parent:pendingUnitCount:)` are
// class methods of Objective-C (`progressWithTotalUnitCount:`,
// `progressWithTotalUnitCount:parent:pendingUnitCount:`), whose selectors an initializer cannot
// carry. The string types are in include/Foundation/NSProgress.h.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSProgress)
open class Progress: NSObject, @unchecked Sendable {
    // https://developer.apple.com/documentation/foundation/progress/fileoperationkind-swift.struct
    public typealias FileOperationKind = __NSProgressFileOperationKind

    public typealias PublishingHandler = @Sendable (Progress) -> Progress.UnpublishingHandler?

    public typealias UnpublishingHandler = @Sendable () -> Void

    public override init() {
        nashiUnimplemented("Progress.init()")
    }

    @objc(initWithParent:userInfo:)
    public init(parent parentProgressOrNil: Progress?, userInfo userInfoOrNil: [ProgressUserInfoKey : Any]? = nil) {
        nashiUnimplemented("Progress.init(parent:userInfo:)")
    }

    public convenience init(totalUnitCount unitCount: Int64) {
        nashiUnimplemented("Progress.init(totalUnitCount:)")
    }

    public convenience init(totalUnitCount unitCount: Int64, parent: Progress, pendingUnitCount portionOfParentTotalUnitCount: Int64) {
        nashiUnimplemented("Progress.init(totalUnitCount:parent:pendingUnitCount:)")
    }

    @objc(discreteProgressWithTotalUnitCount:)
    open class func discreteProgress(totalUnitCount unitCount: Int64) -> Progress {
        nashiUnimplemented("Progress.discreteProgress(totalUnitCount:)")
    }

    @objc(currentProgress)
    open class func current() -> Progress? {
        nashiUnimplemented("Progress.current()")
    }

    @objc(becomeCurrentWithPendingUnitCount:)
    open func becomeCurrent(withPendingUnitCount unitCount: Int64) {
        nashiUnimplemented("Progress.becomeCurrent(withPendingUnitCount:)")
    }

    @objc(resignCurrent)
    open func resignCurrent() {
        nashiUnimplemented("Progress.resignCurrent()")
    }

    @objc(addChild:withPendingUnitCount:)
    open func addChild(_ child: Progress, withPendingUnitCount inUnitCount: Int64) {
        nashiUnimplemented("Progress.addChild(_:withPendingUnitCount:)")
    }

    public func performAsCurrent<ReturnType>(withPendingUnitCount unitCount: Int64, using work: () throws -> ReturnType) rethrows -> ReturnType {
        nashiUnimplemented("Progress.performAsCurrent(withPendingUnitCount:using:)")
    }

    @objc(totalUnitCount)
    open var totalUnitCount: Int64 {
        get { nashiUnimplemented("Progress.totalUnitCount") }
        set { nashiUnimplemented("Progress.totalUnitCount") }
    }

    @objc(completedUnitCount)
    open var completedUnitCount: Int64 {
        get { nashiUnimplemented("Progress.completedUnitCount") }
        set { nashiUnimplemented("Progress.completedUnitCount") }
    }

    @objc(localizedDescription)
    open var localizedDescription: String! {
        get { nashiUnimplemented("Progress.localizedDescription") }
        set { nashiUnimplemented("Progress.localizedDescription") }
    }

    @objc(localizedAdditionalDescription)
    open var localizedAdditionalDescription: String! {
        get { nashiUnimplemented("Progress.localizedAdditionalDescription") }
        set { nashiUnimplemented("Progress.localizedAdditionalDescription") }
    }

    @objc(cancellable)
    open var isCancellable: Bool {
        @objc(isCancellable) get { nashiUnimplemented("Progress.isCancellable") }
        set { nashiUnimplemented("Progress.isCancellable") }
    }

    @objc(pausable)
    open var isPausable: Bool {
        @objc(isPausable) get { nashiUnimplemented("Progress.isPausable") }
        set { nashiUnimplemented("Progress.isPausable") }
    }

    @objc(cancelled)
    open var isCancelled: Bool {
        @objc(isCancelled) get { nashiUnimplemented("Progress.isCancelled") }
    }

    @objc(paused)
    open var isPaused: Bool {
        @objc(isPaused) get { nashiUnimplemented("Progress.isPaused") }
    }

    @objc(cancellationHandler)
    open var cancellationHandler: (@Sendable () -> Void)? {
        get { nashiUnimplemented("Progress.cancellationHandler") }
        set { nashiUnimplemented("Progress.cancellationHandler") }
    }

    @objc(pausingHandler)
    open var pausingHandler: (@Sendable () -> Void)? {
        get { nashiUnimplemented("Progress.pausingHandler") }
        set { nashiUnimplemented("Progress.pausingHandler") }
    }

    @objc(resumingHandler)
    open var resumingHandler: (@Sendable () -> Void)? {
        get { nashiUnimplemented("Progress.resumingHandler") }
        set { nashiUnimplemented("Progress.resumingHandler") }
    }

    @objc(indeterminate)
    open var isIndeterminate: Bool {
        @objc(isIndeterminate) get { nashiUnimplemented("Progress.isIndeterminate") }
    }

    @objc(fractionCompleted)
    open var fractionCompleted: Double {
        get { nashiUnimplemented("Progress.fractionCompleted") }
    }

    @objc(finished)
    open var isFinished: Bool {
        @objc(isFinished) get { nashiUnimplemented("Progress.isFinished") }
    }

    @objc(cancel)
    open func cancel() {
        nashiUnimplemented("Progress.cancel()")
    }

    @objc(pause)
    open func pause() {
        nashiUnimplemented("Progress.pause()")
    }

    @objc(resume)
    open func resume() {
        nashiUnimplemented("Progress.resume()")
    }

    @objc(userInfo)
    open var userInfo: [ProgressUserInfoKey : Any] {
        get { nashiUnimplemented("Progress.userInfo") }
    }

    @objc(setUserInfoObject:forKey:)
    open func setUserInfoObject(_ objectOrNil: Any?, forKey key: ProgressUserInfoKey) {
        nashiUnimplemented("Progress.setUserInfoObject(_:forKey:)")
    }

    @objc(kind)
    open var kind: ProgressKind? {
        get { nashiUnimplemented("Progress.kind") }
        set { nashiUnimplemented("Progress.kind") }
    }

    @objc(fileOperationKind)
    open var fileOperationKind: Progress.FileOperationKind? {
        get { nashiUnimplemented("Progress.fileOperationKind") }
        set { nashiUnimplemented("Progress.fileOperationKind") }
    }

    @objc(fileURL)
    open var fileURL: URL? {
        get { nashiUnimplemented("Progress.fileURL") }
        set { nashiUnimplemented("Progress.fileURL") }
    }

    public var estimatedTimeRemaining: TimeInterval? {
        get { nashiUnimplemented("Progress.estimatedTimeRemaining") }
        set { nashiUnimplemented("Progress.estimatedTimeRemaining") }
    }

    public var throughput: Int? {
        get { nashiUnimplemented("Progress.throughput") }
        set { nashiUnimplemented("Progress.throughput") }
    }

    public var fileTotalCount: Int? {
        get { nashiUnimplemented("Progress.fileTotalCount") }
        set { nashiUnimplemented("Progress.fileTotalCount") }
    }

    public var fileCompletedCount: Int? {
        get { nashiUnimplemented("Progress.fileCompletedCount") }
        set { nashiUnimplemented("Progress.fileCompletedCount") }
    }
}

@objc(NSProgressReporting)
public protocol ProgressReporting: NSObjectProtocol {
    @objc(progress)
    var progress: Progress { get }
}

extension ProgressKind {
    public static var file: ProgressKind { nashiUnimplemented("ProgressKind.file") }
}

extension ProgressUserInfoKey {
    public static var estimatedTimeRemainingKey: ProgressUserInfoKey { nashiUnimplemented("ProgressUserInfoKey.estimatedTimeRemainingKey") }

    public static var throughputKey: ProgressUserInfoKey { nashiUnimplemented("ProgressUserInfoKey.throughputKey") }

    public static var fileCompletedCountKey: ProgressUserInfoKey { nashiUnimplemented("ProgressUserInfoKey.fileCompletedCountKey") }

    public static var fileOperationKindKey: ProgressUserInfoKey { nashiUnimplemented("ProgressUserInfoKey.fileOperationKindKey") }

    public static var fileTotalCountKey: ProgressUserInfoKey { nashiUnimplemented("ProgressUserInfoKey.fileTotalCountKey") }

    public static var fileURLKey: ProgressUserInfoKey { nashiUnimplemented("ProgressUserInfoKey.fileURLKey") }
}

extension Progress.FileOperationKind {
    public static var copying: Progress.FileOperationKind { nashiUnimplemented("Progress.FileOperationKind.copying") }

    public static var decompressingAfterDownloading: Progress.FileOperationKind { nashiUnimplemented("Progress.FileOperationKind.decompressingAfterDownloading") }

    public static var downloading: Progress.FileOperationKind { nashiUnimplemented("Progress.FileOperationKind.downloading") }

    public static var uploading: Progress.FileOperationKind { nashiUnimplemented("Progress.FileOperationKind.uploading") }

    public static var receiving: Progress.FileOperationKind { nashiUnimplemented("Progress.FileOperationKind.receiving") }
}
