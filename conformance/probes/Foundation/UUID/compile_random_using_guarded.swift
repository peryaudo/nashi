// SPDX-License-Identifier: Apache-2.0
// Compile probe of UUID.random(using:), available from iOS 26.4. The oracle's SDK (26.2) does not
// declare it, so on Darwin only Swift 6.3 and later (Xcode 26.4, the iOS 26.4 SDK) names it. A
// golden made by an older Xcode attests nothing about its signature.
import Foundation
import ProbeKit

#if !canImport(Darwin) || compiler(>=6.3)
private struct ZeroGenerator: RandomNumberGenerator {
    mutating func next() -> UInt64 { 0 }
}
#endif

func probe_Foundation_UUID_compile_random_using_guarded(_ r: Recorder) {
    #if !canImport(Darwin) || compiler(>=6.3)
    if #available(iOS 26.4, *) {
        var g = ZeroGenerator()
        let v: UUID = UUID.random(using: &g)
        _ = v
    }
    #endif
    r.record("compiles", true)
}
