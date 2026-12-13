// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiverDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyedUnarchiverDelegate(_ r: Recorder) {
    func check<T: NSKeyedUnarchiverDelegate>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
