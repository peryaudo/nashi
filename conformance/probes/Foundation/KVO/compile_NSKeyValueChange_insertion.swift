// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChange.insertion: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChange_insertion(_ r: Recorder) {
    let f: NSKeyValueChange = NSKeyValueChange.insertion
    _ = f
    r.record("compiled", true)
}
