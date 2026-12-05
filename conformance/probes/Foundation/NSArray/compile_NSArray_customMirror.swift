// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.customMirror: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_customMirror(_ r: Recorder) {
    let f: (NSArray) -> Mirror = { $0.customMirror }
    _ = f
    r.record("compiled", true)
}
