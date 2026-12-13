// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.random(using:), guarded for iOS 26.4.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_random_using(_ r: Recorder) {
    var g = SystemRandomNumberGenerator()
    if #available(iOS 26.4, macOS 26.4, *) {
        let v: UUID = UUID.random(using: &g)
        _ = v
    }
    r.record("compiles", true)
}
