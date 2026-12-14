// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChangeKey.kindKey: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChangeKey_kindKey(_ r: Recorder) {
    let f: NSKeyValueChangeKey = NSKeyValueChangeKey.kindKey
    _ = f
    r.record("compiled", true)
}
