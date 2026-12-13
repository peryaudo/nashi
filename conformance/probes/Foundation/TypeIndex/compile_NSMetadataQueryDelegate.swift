// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMetadataQueryDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSMetadataQueryDelegate(_ r: Recorder) {
    func check<T: NSMetadataQueryDelegate>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
