// SPDX-License-Identifier: Apache-2.0
// Compile probe of Pipe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Pipe(_ r: Recorder) {
    let type: AnyObject.Type = Pipe.self
    _ = type
    r.record("compiled", true)
}
