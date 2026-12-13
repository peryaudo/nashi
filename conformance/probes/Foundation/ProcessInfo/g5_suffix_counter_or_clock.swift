// SPDX-License-Identifier: Apache-2.0
// G5: the last field across reads separated by driven run-loop waits: a counter moves by small steps, a clock by the wait.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g5_suffix_counter_or_clock(_ r: Recorder) {
    func last() -> UInt64? {
        let s = ProcessInfo.processInfo.globallyUniqueString
        guard let f = s.split(separator: "-", omittingEmptySubsequences: false).last else { return nil }
        return UInt64(f, radix: 16)
    }
    let a = last()
    let b = last()
    RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.2))
    let c = last()
    r.record("parsed", a != nil && b != nil && c != nil)
    guard let a, let b, let c else { return }
    r.record("back_to_back_increases", b > a)
    r.record("back_to_back_step_small", b > a && b - a < 1000)
    r.record("after_wait_increases", c > b)
    r.record("after_wait_step_small", c > b && c - b < 1000)
    r.record("after_wait_step_exceeds_wait_unit", c > b && c - b > 100_000)
}
