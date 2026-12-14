// SPDX-License-Identifier: Apache-2.0
// K5: the calls the replace methods make to a subclass's replacementString.
import Foundation
import ProbeKit

final class PE_k4_override_replacement_string_Regex: NSRegularExpression, @unchecked Sendable {
    var log: [String] = []
    override func replacementString(for result: NSTextCheckingResult, in string: String, offset: Int, template templ: String) -> String {
        log.append("location=\(result.range.location) length=\(result.range.length) offset=\(offset) template=\(templ) string=\(string)")
        return "<\(log.count)>"
    }
}

func probe_Foundation_NSRegularExpression_k4_override_replacement_string(_ r: Recorder) {
    let subject = "xaayaaaaz"
    let range = NSRange(location: 0, length: subject.utf16.count)
    guard let replacing = try? PE_k4_override_replacement_string_Regex(pattern: "a+"),
          let inPlace = try? PE_k4_override_replacement_string_Regex(pattern: "a+") else { r.record("created", false); return }
    r.record("replacing_result", replacing.stringByReplacingMatches(in: subject, range: range, withTemplate: "[$0]"))
    r.record("replacing_calls", replacing.log)
    let mutable = NSMutableString(string: subject)
    r.record("in_place_count", inPlace.replaceMatches(in: mutable, range: range, withTemplate: "[$0]"))
    r.record("in_place_result", mutable as String)
    r.record("in_place_calls", inPlace.log)
}
