// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init(_ r: Recorder) {
    let f: () -> NSArray = { NSArray() }
    _ = f
    r.record("compiled", true)
}
