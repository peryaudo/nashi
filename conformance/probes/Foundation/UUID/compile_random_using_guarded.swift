// SPDX-License-Identifier: Apache-2.0
// Compile probe of UUID.random(using:), available from iOS 26.4: does the oracle's SDK declare it?
import Foundation
import ProbeKit

private struct ZeroGenerator: RandomNumberGenerator {
    mutating func next() -> UInt64 { 0 }
}

func probe_Foundation_UUID_compile_random_using_guarded(_ r: Recorder) {
    if #available(iOS 26.4, *) {
        var g = ZeroGenerator()
        let v: UUID = UUID.random(using: &g)
        _ = v
    }
    r.record("compiles", true)
}
