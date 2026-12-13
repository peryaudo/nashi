// SPDX-License-Identifier: Apache-2.0
// A5: whether the block of performExpiringActivity is entered at all, and whether it is entered before the caller opens the gate it then waits on.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a5_expiring_entry_gate(_ r: Recorder) {
    final class Box: @unchecked Sendable { var entries = 0; var gateOpened: Bool? = nil }
    let box = Box()
    let lock = NSLock()
    let entered = DispatchSemaphore(value: 0)
    let gate = DispatchSemaphore(value: 0)
    let done = DispatchSemaphore(value: 0)
    ProcessInfo.processInfo.performExpiringActivity(withReason: "probe") { _ in
        lock.lock(); box.entries += 1; let first = box.entries == 1; lock.unlock()
        if !first { return }
        entered.signal()
        let opened = gate.wait(timeout: .now() + 0.4) == .success
        lock.lock(); box.gateOpened = opened; lock.unlock()
        done.signal()
    }
    let sawEntry = entered.wait(timeout: .now() + 0.6) == .success
    gate.signal()
    let finished = done.wait(timeout: .now() + 0.6) == .success
    lock.lock()
    r.record("entered_within_wait", sawEntry)
    r.record("block_finished", finished)
    r.record("gate_opened_after_entry", box.gateOpened.map { $0 ? "yes" : "no" } ?? "none")
    r.record("entry_count", box.entries)
    lock.unlock()
}
