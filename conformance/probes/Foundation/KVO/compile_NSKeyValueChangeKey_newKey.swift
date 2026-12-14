// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChangeKey.newKey: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChangeKey_newKey(_ r: Recorder) {
    let f: NSKeyValueChangeKey = NSKeyValueChangeKey.newKey
    _ = f
    r.record("compiled", true)
}
