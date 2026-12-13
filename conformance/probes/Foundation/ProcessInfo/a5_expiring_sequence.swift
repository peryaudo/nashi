// SPDX-License-Identifier: Apache-2.0
// A5: the arguments the block of performExpiringActivity is called with within a bounded wait.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a5_expiring_sequence(_ r: Recorder) {
    final class Box: @unchecked Sendable { var args: [Bool] = []; var onMain: [Bool] = [] }
    let box = Box()
    let lock = NSLock()
    ProcessInfo.processInfo.performExpiringActivity(withReason: "probe") { expired in
        lock.lock(); box.args.append(expired); box.onMain.append(Thread.isMainThread); lock.unlock()
    }
    
    let end = Date().addingTimeInterval(2)
    while Date() < end {
        lock.lock(); let n = box.args.count; lock.unlock()
        if n >= 1 { break }
        _ = RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.02))
    }
    _ = RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.1))
    lock.lock()
    r.record("args", box.args)
    lock.unlock()
}
