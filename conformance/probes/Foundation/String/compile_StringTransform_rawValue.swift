// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_StringTransform_rawValue(_ r: Recorder) {
    let _: (StringTransform) -> String = { $0.rawValue }
    r.record("compiled", true)
}
