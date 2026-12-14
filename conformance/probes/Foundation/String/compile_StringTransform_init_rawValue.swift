// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_StringTransform_init_rawValue(_ r: Recorder) {
    let _: (String) -> StringTransform = StringTransform.init(rawValue:)
    r.record("compiled", true)
}
