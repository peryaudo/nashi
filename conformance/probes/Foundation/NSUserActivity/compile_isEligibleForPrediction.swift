// SPDX-License-Identifier: Apache-2.0
// Compile probe of isEligibleForPrediction: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_isEligibleForPrediction(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, Bool> = \NSUserActivity.isEligibleForPrediction
    _ = f
    r.record("compiled", true)
}
