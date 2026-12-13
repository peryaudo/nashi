// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMetadataQueryDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSMetadataQueryDelegate(_ r: Recorder) {
    let type: Any.Type = (any NSMetadataQueryDelegate).self
    _ = type
    r.record("compiled", true)
}
