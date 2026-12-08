// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_embedding_and_override_marks(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    var results: [String: String] = [:]
    for scalar in [0x202A, 0x202B, 0x202C, 0x202D, 0x202E] as [UInt32] {
        let mark = String(Character(Unicode.Scalar(scalar)!))
        results[String(scalar, radix: 16, uppercase: true)] = u.appendingPathExtension("t" + mark + "xt").absoluteString
    }
    r.record("absoluteStringByMark", results)
}
