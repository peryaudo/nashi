// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCanonical_starter_pair(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("bengali", sc("\u{9C7}\u{9BE}".precomposedStringWithCanonicalMapping))
    r.record("oriya", sc("\u{B47}\u{B3E}".precomposedStringWithCanonicalMapping))
    r.record("tamil", sc("\u{BC6}\u{BBE}".precomposedStringWithCanonicalMapping))
    r.record("kana", sc("\u{304B}\u{3099}".precomposedStringWithCanonicalMapping))
}
