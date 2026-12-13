// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMapTable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSMapTable(_ r: Recorder) {
    let type: AnyObject.Type = NSMapTable<AnyObject, AnyObject>.self
    _ = type
    r.record("compiled", true)
}
