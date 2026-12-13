// SPDX-License-Identifier: Apache-2.0
// Compile probe of title: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_title(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, String?> = \NSUserActivity.title
    _ = f
    r.record("compiled", true)
}
