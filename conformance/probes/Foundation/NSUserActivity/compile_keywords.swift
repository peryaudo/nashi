// SPDX-License-Identifier: Apache-2.0
// Compile probe of keywords: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_keywords(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, Set<String>> = \NSUserActivity.keywords
    _ = f
    r.record("compiled", true)
}
