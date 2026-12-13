// SPDX-License-Identifier: Apache-2.0
// G5: ticks of the last field per second of CLOCK_MONOTONIC_RAW over three driven intervals, classified by candidate unit.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g5_suffix_tick_rate(_ r: Recorder) {
    func now() -> Double {
        var ts = timespec()
        clock_gettime(CLOCK_MONOTONIC_RAW, &ts)
        return Double(ts.tv_sec) + Double(ts.tv_nsec) / 1e9
    }
    // The suffix and the monotonic time of the middle of the read that made it.
    func sample() -> (ticks: UInt64, time: Double)? {
        let before = now()
        let s = ProcessInfo.processInfo.globallyUniqueString
        let after = now()
        guard let f = s.split(separator: "-", omittingEmptySubsequences: false).last,
              let ticks = UInt64(f, radix: 16) else { return nil }
        return (ticks, (before + after) / 2)
    }
    func unit(_ rate: Double) -> String {
        let candidates: [(String, Double)] = [
            ("milliseconds", 1e3), ("microseconds", 1e6), ("24MHz", 24e6),
            ("100ns", 1e7), ("nanoseconds", 1e9),
        ]
        return candidates.first { abs(rate / $0.1 - 1) < 0.02 }?.0 ?? "other"
    }
    var units: [String] = []
    for interval in [0.1, 0.2, 0.3] {
        guard let a = sample() else { break }
        while now() - a.time < interval {
            RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.005))
        }
        guard let b = sample(), b.ticks > a.ticks else { break }
        units.append(unit(Double(b.ticks - a.ticks) / (b.time - a.time)))
    }
    r.record("units", units)
}
