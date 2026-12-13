// SPDX-License-Identifier: Apache-2.0
// Compile probe of targetContentIdentifier: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_targetContentIdentifier(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, String?> = \NSUserActivity.targetContentIdentifier
    _ = f
    r.record("compiled", true)
}
