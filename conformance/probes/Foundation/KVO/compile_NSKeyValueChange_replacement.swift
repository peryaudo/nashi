// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChange.replacement: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChange_replacement(_ r: Recorder) {
    let f: NSKeyValueChange = NSKeyValueChange.replacement
    _ = f
    r.record("compiled", true)
}
