// SPDX-License-Identifier: Apache-2.0
// A5: whether the block of performExpiringActivity runs inline: the block waits for a gate that only the caller opens after the call returns.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a5_expiring_not_synchronous(_ r: Recorder) {
    final class Box: @unchecked Sendable { var gateOpened: Bool? = nil }
    let box = Box()
    let lock = NSLock()
    let gate = DispatchSemaphore(value: 0)
    let done = DispatchSemaphore(value: 0)
    ProcessInfo.processInfo.performExpiringActivity(withReason: "probe") { _ in
        let opened = gate.wait(timeout: .now() + 0.3) == .success
        lock.lock()
        if box.gateOpened == nil { box.gateOpened = opened; done.signal() }
        lock.unlock()
    }
    gate.signal()
    let finished = done.wait(timeout: .now() + 0.6) == .success
    lock.lock()
    r.record("block_finished", finished)
    r.record("gate_opened_after_return", box.gateOpened.map { $0 ? "yes" : "no" } ?? "none")
    lock.unlock()
}
