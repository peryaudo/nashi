// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSUserActivityPersistentIdentifier: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_NSUserActivityPersistentIdentifier(_ r: Recorder) {
    let type: NSUserActivityPersistentIdentifier.Type = String.self
    _ = type
    r.record("compiled", true)
}
