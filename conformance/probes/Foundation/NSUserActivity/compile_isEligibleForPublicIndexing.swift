// SPDX-License-Identifier: Apache-2.0
// Compile probe of isEligibleForPublicIndexing: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_isEligibleForPublicIndexing(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, Bool> = \NSUserActivity.isEligibleForPublicIndexing
    _ = f
    r.record("compiled", true)
}
