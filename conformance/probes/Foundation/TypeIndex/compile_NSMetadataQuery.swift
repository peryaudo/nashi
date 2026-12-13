// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMetadataQuery: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSMetadataQuery(_ r: Recorder) {
    let type: AnyObject.Type = NSMetadataQuery.self
    _ = type
    r.record("compiled", true)
}
