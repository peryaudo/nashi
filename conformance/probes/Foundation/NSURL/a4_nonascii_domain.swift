// SPDX-License-Identifier: Apache-2.0
// A4: non-ASCII code points, from the first beyond ASCII to the supplementary planes, as <c> in t<c>xt.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a4_nonascii_domain(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a/b") else {
        r.record("unwrapped_n", false)
        return
    }
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("unwrapped_u", false)
        return
    }
    let points: [UInt32] = [0x80, 0x85, 0x9F, 0xA0, 0xA1, 0xAD, 0xE9, 0xFF, 0x100, 0x3A9, 0x7FF, 0x800, 0x2028, 0x2029, 0x3000, 0xFEFF, 0xFFFD, 0xFFFF, 0x10000, 0x1F600, 0x10FFFF]
    var fromClass: [String?] = []
    var fromURL: [String] = []
    for v in points {
        let ext = "t" + String(Character(Unicode.Scalar(v)!)) + "xt"
        fromClass.append(n.appendingPathExtension(ext)?.absoluteString)
        fromURL.append(u.appendingPathExtension(ext).absoluteString)
    }
    r.record("points", points.map { Int($0) })
    r.record("nsurl_absoluteStrings", fromClass)
    r.record("url_absoluteStrings", fromURL)
}
