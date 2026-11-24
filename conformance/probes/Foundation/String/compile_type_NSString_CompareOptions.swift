// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_type_NSString_CompareOptions(_ r: Recorder) {
    func require<T: OptionSet & Sendable>(_ type: T.Type) {}
    require(NSString.CompareOptions.self)

    r.record("compiled", true)
}
