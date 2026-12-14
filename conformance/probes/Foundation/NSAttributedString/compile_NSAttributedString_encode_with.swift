// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_encode_with(_ r: Recorder) {
    let value = NSAttributedString(string: "")
    let encode: (NSCoder) -> Void = value.encode(with:)
    _ = encode
    r.record("compiled", true)
}
