// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.description, reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_description_other(_ r: Recorder) {
    let t: String = NSSet().description
    _ = t
    r.record("compiled", true)
}
