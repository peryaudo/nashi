// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_type_NSString_EnumerationOptions(_ r: Recorder) {
    func require<T: OptionSet & Sendable>(_ type: T.Type) {}
    require(NSString.EnumerationOptions.self)

    r.record("compiled", true)
}
