// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_encode_with(_ r: Recorder) {
    let value = NSMutableAttributedString(string: "")
    let encode: (NSCoder) -> Void = value.encode(with:)
    _ = encode
    r.record("compiled", true)
}
