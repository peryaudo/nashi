// SPDX-License-Identifier: Apache-2.0
// F2: the codes of the errors unarchivedObject(ofClass:from:) throws for empty Data and for the
// bytes of "hello", compared with each of the five NSCoder error constants.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_f2_error_code_names(_ r: Recorder) {
    let constants: [(String, Int)] = [("NSCoderErrorMinimum", NSCoderErrorMinimum), ("NSCoderErrorMaximum", NSCoderErrorMaximum),
                                      ("NSCoderReadCorruptError", NSCoderReadCorruptError), ("NSCoderValueNotFoundError", NSCoderValueNotFoundError),
                                      ("NSCoderInvalidValueError", NSCoderInvalidValueError)]
    var out: [String: Any] = [:]
    for (name, input) in [("empty", Data()), ("ascii", Data("hello".utf8))] {
        var code: Int? = nil
        do {
            _ = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: input)
        } catch {
            code = (error as NSError).code
        }
        out[name] = code.map { c in constants.filter { $0.1 == c }.map { $0.0 } } as Any
    }
    r.record("matching_constants", out)
}
