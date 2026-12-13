// SPDX-License-Identifier: Apache-2.0
// Compile probe of ListFormatter: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ListFormatter(_ r: Recorder) {
    let type: AnyObject.Type = ListFormatter.self
    _ = type
    r.record("compiled", true)
}
