// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSUserActivity: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_NSUserActivity(_ r: Recorder) {
    let type: NSObject.Type = NSUserActivity.self
    _ = type
    r.record("compiled", true)
}
