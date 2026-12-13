// SPDX-License-Identifier: Apache-2.0
// Compile probe of resignCurrent(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_resignCurrent(_ r: Recorder) {
    let f: (NSUserActivity) -> () -> Void = NSUserActivity.resignCurrent
    _ = f
    r.record("compiled", true)
}
