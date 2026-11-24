// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_type_EnumerationOptions(_ r: Recorder) {
    let type: NSString.EnumerationOptions.Type = String.EnumerationOptions.self
    _ = type

    r.record("compiled", true)
}
