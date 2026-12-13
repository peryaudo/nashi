// SPDX-License-Identifier: Apache-2.0
// G5: the step of the last field between two reads, back to back and across a driven run-loop wait, against the
// monotonic time measured around each read, at the nominal 24 MHz.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g5_suffix_counter_or_clock(_ r: Recorder) {
    func now() -> Double {
        var ts = timespec()
        clock_gettime(CLOCK_MONOTONIC_RAW, &ts)
        return Double(ts.tv_sec) + Double(ts.tv_nsec) / 1e9
    }
    // The suffix and the monotonic times just before and after the read that made it.
    func sample() -> (ticks: UInt64, before: Double, after: Double)? {
        let before = now()
        let s = ProcessInfo.processInfo.globallyUniqueString
        let after = now()
        guard let f = s.split(separator: "-", omittingEmptySubsequences: false).last,
              let ticks = UInt64(f, radix: 16) else { return nil }
        return (ticks, before, after)
    }
    typealias Sample = (ticks: UInt64, before: Double, after: Double)
    // The clock was read between `before` and `after` of each sample, which bounds the step from both sides.
    // The margins are 2% for the rate and 240 ticks (10 microseconds) for clock granularity.
    func withinElapsed(_ x: Sample, _ y: Sample) -> Bool {
        guard y.ticks > x.ticks else { return false }
        let step = Double(y.ticks - x.ticks)
        let least = (y.before - x.after) * 24e6 * 0.98 - 240
        let most = (y.after - x.before) * 24e6 * 1.02 + 240
        return step >= least && step <= most
    }
    let a = sample()
    let b = sample()
    RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.2))
    let c = sample()
    r.record("parsed", a != nil && b != nil && c != nil)
    guard let a, let b, let c else { return }
    r.record("back_to_back_increases", b.ticks > a.ticks)
    r.record("back_to_back_step_within_elapsed", withinElapsed(a, b))
    r.record("after_wait_increases", c.ticks > b.ticks)
    r.record("after_wait_step_within_elapsed", withinElapsed(b, c))
    r.record("after_wait_step_small", c.ticks > b.ticks && c.ticks - b.ticks < 1000)
    r.record("after_wait_step_exceeds_wait_unit", c.ticks > b.ticks && c.ticks - b.ticks > 100_000)
}
