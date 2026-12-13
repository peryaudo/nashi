// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTemporaryDirectory(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_func_NSTemporaryDirectory(_ r: Recorder) {
    let f: () -> String = { NSTemporaryDirectory() }
    _ = f
    r.record("compiled", true)
}
