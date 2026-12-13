// SPDX-License-Identifier: Apache-2.0
// Compile probe of delegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_delegate(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, (any NSUserActivityDelegate)?> = \NSUserActivity.delegate
    _ = f
    r.record("compiled", true)
}
