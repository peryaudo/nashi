// SPDX-License-Identifier: Apache-2.0
// Compile probe of persistentIdentifier: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_persistentIdentifier(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, NSUserActivityPersistentIdentifier?> = \NSUserActivity.persistentIdentifier
    _ = f
    r.record("compiled", true)
}
