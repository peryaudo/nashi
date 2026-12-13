// SPDX-License-Identifier: Apache-2.0
// Compile probe of referrerURL: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_referrerURL(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, URL?> = \NSUserActivity.referrerURL
    _ = f
    r.record("compiled", true)
}
