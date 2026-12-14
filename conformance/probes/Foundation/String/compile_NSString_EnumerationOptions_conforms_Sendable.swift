// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_conforms_Sendable(_ r: Recorder) {
    func require<T: Sendable>(_ type: T.Type) {}
    require(NSString.EnumerationOptions.self)
    r.record("compiled", true)
}
