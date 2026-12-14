// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringKey.Value.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringKey_Value(_ r: Recorder) {
    func check<T: AttributedStringKey>(_ type: T.Type, _ value: T.Value) -> T.Value {
        value
    }
    r.record("compiled", true)
}
