// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_appending_combining_mark(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let joined = "e".appending("\u{301}")
    r.record("scalars", sc(joined))
    r.record("characterCount", joined.count)
    r.record("equalsPrecomposed", joined == "\u{E9}")
}
