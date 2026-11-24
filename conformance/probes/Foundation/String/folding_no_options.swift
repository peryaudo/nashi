// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_no_options(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("mixedCase", "MiXed".folding(options: [], locale: nil))
    r.record("decomposed", sc("e\u{301}".folding(options: [], locale: nil)))
    r.record("precomposed", sc("\u{E9}".folding(options: [], locale: nil)))
}
