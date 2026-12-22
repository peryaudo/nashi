// SPDX-License-Identifier: Apache-2.0
// The progress of a task (docs/spec/Foundation/TaskProgress.md): 100 units, shared between a
// part for sending, which is done once the response has arrived, and a part for receiving.

import ObjectiveC
import FoundationEssentials
internal import Synchronization

internal final class URLSessionTaskProgress: Progress, @unchecked Sendable {
    private weak var task: URLSessionTask?
    private let sendShare: Int64
    private let send = Progress.discreteProgress(totalUnitCount: 1)
    private let receive = Progress.discreteProgress(totalUnitCount: 100)
    private let transferred = Atomic<Bool>(false)

    @available(*, noasync)
    init(_ task: URLSessionTask) {
        self.task = task
        sendShare = task is URLSessionUploadTask ? 95 : 5
        super.init(parent: Progress.current(), userInfo: nil)
        totalUnitCount = 100
        kind = .file
        addChild(send, withPendingUnitCount: sendShare)
        addChild(receive, withPendingUnitCount: 100 - sendShare)
    }

    /// Brings the two parts up to what the task has seen. The caller holds the task's
    /// progress lock, so that an older state never follows a newer one.
    func update(_ state: URLSessionTask.Status) {
        if state.transferred { transferred.store(true, ordering: .releasing) }
        guard state.response != nil || state.transferred else { return }
        send.completedUnitCount = 1
        let length = state.response?.expectedContentLength ?? -1
        if length > 0 { receive.totalUnitCount = length }
        // Without a length each delivery is one unit of 100, and the last is the end's.
        receive.completedUnitCount = state.transferred ? receive.totalUnitCount
            : length > 0 ? state.received : min(state.deliveries, 99)
    }

    // A parent that takes a task's progress after the transfer is credited with the sending
    // part alone (the probe parent_adds_completed_task).
    override var attachmentCounts: (total: Int64, completed: Int64)? {
        transferred.load(ordering: .acquiring) ? (100, sendShare) : nil
    }

    override func cancel() {
        super.cancel()
        task?.cancelTransfer()
    }

    override func pause() {
        let wasPaused = isPaused
        super.pause()
        if !wasPaused { task?.suspendTransfer() }
    }

    override func resume() {
        let wasPaused = isPaused
        super.resume()
        if wasPaused { task?.resumeFromProgress() }
    }

    // What the task's own methods tell the progress, without calling back into the task.
    func taskCancelled() { super.cancel() }
    func taskSuspended() { super.pause() }
    func taskResumed() { super.resume() }
}
