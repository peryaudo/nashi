// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringKey.name.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringKey_name(_ r: Recorder) {
    func check<T: AttributedStringKey>(_ type: T.Type) -> String {
        type.name
    }
    r.record("compiled", true)
}
