// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPurgeableData: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSPurgeableData(_ r: Recorder) {
    let type: AnyObject.Type = NSPurgeableData.self
    _ = type
    r.record("compiled", true)
}
