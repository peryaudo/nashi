// SPDX-License-Identifier: Apache-2.0
// Compile probe of needsSave: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_needsSave(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, Bool> = \NSUserActivity.needsSave
    _ = f
    r.record("compiled", true)
}
