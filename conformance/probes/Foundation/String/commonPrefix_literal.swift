// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_literal(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("Ma\u{308}dx".commonPrefix(with: "M\u{E4}dy", options: .literal)))
}
