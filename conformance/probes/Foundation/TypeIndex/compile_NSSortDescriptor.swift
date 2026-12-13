// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSortDescriptor: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSortDescriptor(_ r: Recorder) {
    let type: AnyObject.Type = NSSortDescriptor.self
    _ = type
    r.record("compiled", true)
}
