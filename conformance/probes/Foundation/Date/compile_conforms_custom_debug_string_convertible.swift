// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_conforms_custom_debug_string_convertible(_ r: Recorder) {
    func require<T: CustomDebugStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(Date.self))
}
