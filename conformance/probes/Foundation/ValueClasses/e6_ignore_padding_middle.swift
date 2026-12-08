// SPDX-License-Identifier: Apache-2.0
// E6: init(base64Encoded:options: .ignoreUnknownCharacters) of the text "QQ==QUJD": nil, or the bytes.
import Foundation
import ProbeKit

/// The bytes of a data object as integers, read with getBytes(_:length:) into a buffer of the probe.
private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

func probe_Foundation_ValueClasses_e6_ignore_padding_middle(_ r: Recorder) {
    let d = NSData(base64Encoded: "QQ==QUJD", options: .ignoreUnknownCharacters)
    r.record("non_nil", d != nil)
    r.record("bytes", d.map { bytes($0) })
}
