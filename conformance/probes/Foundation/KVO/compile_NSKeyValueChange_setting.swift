// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChange.setting: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChange_setting(_ r: Recorder) {
    let f: NSKeyValueChange = NSKeyValueChange.setting
    _ = f
    r.record("compiled", true)
}
