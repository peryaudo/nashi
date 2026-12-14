// SPDX-License-Identifier: Apache-2.0
// Compile probe of the type alias FourCharCode: it names UInt32.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_typealias_FourCharCode(_ r: Recorder) {
    let type: FourCharCode.Type = UInt32.self
    _ = type
    r.record("compiled", true)
}
