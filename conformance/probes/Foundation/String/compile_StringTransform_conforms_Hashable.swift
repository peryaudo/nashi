// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_StringTransform_conforms_Hashable(_ r: Recorder) {
    func require<T: Hashable>(_ type: T.Type) {}
    require(StringTransform.self)
    r.record("compiled", true)
}
