// SPDX-License-Identifier: Apache-2.0
// K3: a result held as nonisolated(unsafe) crosses into a @Sendable closure.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_k3_result_sendable(_ r: Recorder) {
    func run(_ body: @Sendable () -> String) -> String { body() }
    guard let re = try? NSRegularExpression(pattern: "b") else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "ab", range: NSRange(location: 0, length: 2)) else { r.record("found", false); return }
    nonisolated(unsafe) let held = m
    r.record("range", run { let x = held.range; return "{\(x.location), \(x.length)}" })
}
