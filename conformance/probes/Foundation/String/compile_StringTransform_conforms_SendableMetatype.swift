// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_StringTransform_conforms_SendableMetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_ type: T.Type) {}
    require(StringTransform.self)
    r.record("compiled", true)
}
