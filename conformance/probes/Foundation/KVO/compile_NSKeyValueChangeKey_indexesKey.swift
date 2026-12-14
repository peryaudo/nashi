// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChangeKey.indexesKey: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChangeKey_indexesKey(_ r: Recorder) {
    let f: NSKeyValueChangeKey = NSKeyValueChangeKey.indexesKey
    _ = f
    r.record("compiled", true)
}
