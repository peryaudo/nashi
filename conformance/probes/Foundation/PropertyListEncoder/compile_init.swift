// SPDX-License-Identifier: Apache-2.0
// Compile probe: init() takes nothing and does not fail.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_compile_init(_ r: Recorder) {
    let f: () -> PropertyListEncoder = PropertyListEncoder.init
    _ = f
    r.record("compiles", true)
}
