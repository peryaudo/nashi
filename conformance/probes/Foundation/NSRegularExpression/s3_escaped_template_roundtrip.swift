// SPDX-License-Identifier: Apache-2.0
// The escaped template stands for itself.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_s3_escaped_template_roundtrip(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("x") else { r.record("created", false); return }
    let s = "$0 \\ $1 a.b"
    let t = NSRegularExpression.escapedTemplate(for: s)
    r.record("escaped", t)
    r.record("result", re.stringByReplacingMatches(in: "x", range: full("x"), withTemplate: t))
}
