// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.unicodeScalars.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_unicodeScalars(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(_ x: T) -> AttributedString.UnicodeScalarView {
        x.unicodeScalars
    }
    r.record("compiled", true)
}
