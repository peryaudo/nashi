// SPDX-License-Identifier: Apache-2.0
// Compile probe of invalidate(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_invalidate(_ r: Recorder) {
    let f: (NSUserActivity) -> () -> Void = NSUserActivity.invalidate
    _ = f
    r.record("compiled", true)
}
