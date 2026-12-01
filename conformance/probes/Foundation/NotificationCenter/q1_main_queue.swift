// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_q1_main_queue(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        let lock = NSLock()
        var called = false
        var mainInside = false
        func set(main: Bool) {
            lock.lock()
            called = true
            mainInside = main
            lock.unlock()
        }
        func read() -> (Bool, Bool) {
            lock.lock()
            defer { lock.unlock() }
            return (called, mainInside)
        }
    }
    let onMain = Thread.isMainThread
    r.record("main_thread", onMain)
    guard onMain else { return }
    let box = Box()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.q1_main_queue.A")
    let token = center.addObserver(forName: name, object: nil, queue: OperationQueue.main) { _ in
        box.set(main: Thread.isMainThread)
    }
    center.post(name: name, object: nil)
    let (called, mainInside) = box.read()
    center.removeObserver(token)
    r.record("called_when_post_returned", called)
    if called {
        r.record("main_inside", mainInside)
    }
}
