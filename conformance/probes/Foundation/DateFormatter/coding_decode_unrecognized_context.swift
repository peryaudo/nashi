// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_coding_decode_unrecognized_context(_ r: Recorder) {
    let inputs = [
        ("standaloneControl", 260),
        ("unrecognized", 265),
        ("max", Int.max),
        ("aboveUInt16", 65_796),
        ("aboveUInt32", 4_294_967_556),
    ]
    for (label, context) in inputs {
        let attributes = NSMutableDictionary(dictionary: [
            "formatterBehavior": NSNumber(value: 1040),
            "formattingContext": NSNumber(value: context),
        ])
        let archiver = NSKeyedArchiver(requiringSecureCoding: false)
        archiver.encode(attributes, forKey: "NS.attributes")
        archiver.finishEncoding()

        do {
            let coder = try NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
            coder.requiresSecureCoding = false
            let decoded = DateFormatter(coder: coder)
            r.record(label + ".initialized", decoded != nil)
            r.record(label + ".rawValue", decoded.map { Int($0.formattingContext.rawValue) })
        } catch {
            r.record(label + ".unarchiverThrew", true)
        }
    }
}
