// SPDX-License-Identifier: Apache-2.0
// Compile probe of UUID.random(using:), available from iOS 26.4. The oracle's SDK (26.2) does not
// declare it, so only the non-Darwin build names it; the golden attests nothing about its signature.
import Foundation
import ProbeKit

#if !canImport(Darwin)
private struct ZeroGenerator: RandomNumberGenerator {
    mutating func next() -> UInt64 { 0 }
}
#endif

func probe_Foundation_UUID_compile_random_using_guarded(_ r: Recorder) {
    #if !canImport(Darwin)
    if #available(iOS 26.4, *) {
        var g = ZeroGenerator()
        let v: UUID = UUID.random(using: &g)
        _ = v
    }
    #endif
    r.record("compiles", true)
}
