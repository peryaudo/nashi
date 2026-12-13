// SPDX-License-Identifier: Apache-2.0
// Compile probe of activityType: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_activityType(_ r: Recorder) {
    let f: KeyPath<NSUserActivity, String> = \NSUserActivity.activityType
    _ = f
    r.record("compiled", true)
}
