// SPDX-License-Identifier: Apache-2.0
// Compile probe of expirationDate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_expirationDate(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, Date?> = \NSUserActivity.expirationDate
    _ = f
    r.record("compiled", true)
}
