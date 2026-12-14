// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringKey.description.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringKey_description(_ r: Recorder) {
    func check<T: AttributedStringKey>(_ key: T) -> String {
        key.description
    }
    r.record("compiled", true)
}
