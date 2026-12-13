// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_q7_post_from_operation(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        let lock = NSLock()
        var operationThread: Thread?
        var blockThread: Thread?
        var calls = 0
    }
    let box = Box()
    let queue = OperationQueue()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.q7_post_from_operation.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { _ in
        box.lock.lock()
        box.blockThread = Thread.current
        box.calls += 1
        box.lock.unlock()
    }
    queue.addOperation {
        box.lock.lock()
        box.operationThread = Thread.current
        box.lock.unlock()
        center.post(name: name, object: nil)
    }
    queue.waitUntilAllOperationsAreFinished()
    box.lock.lock()
    let same = box.blockThread != nil && box.blockThread === box.operationThread
    let calls = box.calls
    box.lock.unlock()
    r.record("calls", calls)
    r.record("block_on_operation_thread", same)
    center.removeObserver(token)
}
