// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_type_CompareOptions(_ r: Recorder) {
    let type: NSString.CompareOptions.Type = String.CompareOptions.self
    _ = type

    r.record("compiled", true)
}
