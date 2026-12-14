// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChangeKey.notificationIsPriorKey: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChangeKey_notificationIsPriorKey(_ r: Recorder) {
    let f: NSKeyValueChangeKey = NSKeyValueChangeKey.notificationIsPriorKey
    _ = f
    r.record("compiled", true)
}
