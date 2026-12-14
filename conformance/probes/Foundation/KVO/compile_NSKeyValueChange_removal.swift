// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChange.removal: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChange_removal(_ r: Recorder) {
    let f: NSKeyValueChange = NSKeyValueChange.removal
    _ = f
    r.record("compiled", true)
}
