// SPDX-License-Identifier: Apache-2.0
// Compile probe of webpageURL: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_webpageURL(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, URL?> = \NSUserActivity.webpageURL
    _ = f
    r.record("compiled", true)
}
