// SPDX-License-Identifier: Apache-2.0
// Compile probe of init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_init(_ r: Recorder) {
    let f: () -> NSUserActivity = NSUserActivity.init
    _ = f
    r.record("compiled", true)
}
