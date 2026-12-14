// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChangeKey.oldKey: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChangeKey_oldKey(_ r: Recorder) {
    let f: NSKeyValueChangeKey = NSKeyValueChangeKey.oldKey
    _ = f
    r.record("compiled", true)
}
