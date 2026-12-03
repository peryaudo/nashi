// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a10_hash_sweep_1000(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let n = 1000
    let base = ns(String(repeating: "a", count: n)).hash
    var changed: [Bool] = []
    for i in 0..<n {
        let s = String(repeating: "a", count: i) + "b" + String(repeating: "a", count: n - i - 1)
        changed.append(ns(s).hash != base)
    }
    r.record("changed", changed)
}
