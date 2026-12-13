// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSUserActivityTypeBrowsingWeb: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_NSUserActivityTypeBrowsingWeb(_ r: Recorder) {
    let f: String = NSUserActivityTypeBrowsingWeb
    _ = f
    r.record("compiled", true)
}
