// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.componentsJoined(by:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_componentsJoined_by(_ r: Recorder) {
    let f: (NSArray, String) -> String = { $0.componentsJoined(by: $1) }
    _ = f
    r.record("compiled", true)
}
