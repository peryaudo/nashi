// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_japanese_lossy_long_leading_mark_runs_other(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func record<S: StringProtocol>(_ name: String, _ s: S) {
        r.record(name + " shiftJIS", bytes(s.data(using: .shiftJIS, allowLossyConversion: true)))
        r.record(name + " japaneseEUC", bytes(s.data(using: .japaneseEUC, allowLossyConversion: true)))
    }
    for (name, run) in [
        ("six", String(repeating: "\u{309A}", count: 6)),
        ("nineMixed", String(repeating: "\u{309A}\u{3099}\u{3099}", count: 3)),
    ] {
        record(name + " string", run + "q3")
        let based = "[m" + run + "q3"
        record(name + " fromBase", based[based.unicodeScalars.index(after: based.startIndex)...])
        let start = based.unicodeScalars.index(based.startIndex, offsetBy: 2)
        record(name + " afterStarter", based[start...])
    }
}
