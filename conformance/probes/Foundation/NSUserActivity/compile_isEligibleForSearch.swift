// SPDX-License-Identifier: Apache-2.0
// Compile probe of isEligibleForSearch: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_isEligibleForSearch(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, Bool> = \NSUserActivity.isEligibleForSearch
    _ = f
    r.record("compiled", true)
}
