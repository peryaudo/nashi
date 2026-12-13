// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMetadataItem: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSMetadataItem(_ r: Recorder) {
    let type: AnyObject.Type = NSMetadataItem.self
    _ = type
    r.record("compiled", true)
}
