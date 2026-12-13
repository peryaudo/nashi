// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_q9_post_from_serial_operation_same_queue(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        let lock = NSLock()
        var records: [String] = []
        func add(_ s: String) {
            lock.lock()
            records.append(s)
            lock.unlock()
        }
    }
    let log = Log()
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.q9_post_from_serial_operation_same_queue.A")
    let token = center.addObserver(forName: name, object: nil, queue: queue) { _ in
        log.add("block")
    }
    queue.addOperation {
        log.add("before")
        center.post(name: name, object: nil)
        log.add("after")
    }
    queue.waitUntilAllOperationsAreFinished()
    log.lock.lock()
    let records = log.records
    log.lock.unlock()
    r.record("records", records)
    center.removeObserver(token)
}
