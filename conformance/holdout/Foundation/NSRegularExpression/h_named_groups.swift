// SPDX-License-Identifier: Apache-2.0
// Ranges of named groups.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_named_groups(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"(?<key>[a-z]+)=(?<value>[0-9]+)?"#) else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "  port= ", range: full("  port= ")) else { r.record("found", false); return }
    r.record("key", rg(m.range(withName: "key")))
    r.record("value", rg(m.range(withName: "value")))
    r.record("missing", rg(m.range(withName: "other")))
}
