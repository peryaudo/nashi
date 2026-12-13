// SPDX-License-Identifier: Apache-2.0
// R6: a keyed archive round trip of a result.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r6_result_archive(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk("(a)|(b)") else { r.record("created", false); return }
    guard let x = re.firstMatch(in: "xb", range: full("xb")) else { r.record("found", false); return }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: x, requiringSecureCoding: true) else { r.record("archived", false); return }
    guard let d = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSTextCheckingResult.self, NSRegularExpression.self], from: data) as? NSTextCheckingResult else { r.record("unarchived", false); return }
    r.record("ranges", groups(d))
    r.record("type", d.resultType.rawValue)
    r.record("pattern", d.regularExpression?.pattern ?? "nil")
}
