// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_type_StringTransform(_ r: Recorder) {
    func require<T: RawRepresentable & Hashable & Sendable>(_ type: T.Type) {}
    require(StringTransform.self)

    r.record("compiled", true)
}
