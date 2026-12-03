// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a10_hash_sweep_150_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let n = 150
    let base = ns(String(repeating: "b", count: n)).hash
    var changed: [Bool] = []
    for i in 0..<n {
        let s = String(repeating: "b", count: i) + "c" + String(repeating: "b", count: n - i - 1)
        changed.append(ns(s).hash != base)
    }
    r.record("changed", changed)
}
