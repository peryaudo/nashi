// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_type_Encoding(_ r: Recorder) {
    func require<T: RawRepresentable & Hashable & Sendable & CustomStringConvertible>(_ type: T.Type) {}
    require(String.Encoding.self)

    r.record("compiled", true)
}
