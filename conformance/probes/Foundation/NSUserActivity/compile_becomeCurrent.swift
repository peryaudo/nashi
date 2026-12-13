// SPDX-License-Identifier: Apache-2.0
// Compile probe of becomeCurrent(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_becomeCurrent(_ r: Recorder) {
    let f: (NSUserActivity) -> () -> Void = NSUserActivity.becomeCurrent
    _ = f
    r.record("compiled", true)
}
