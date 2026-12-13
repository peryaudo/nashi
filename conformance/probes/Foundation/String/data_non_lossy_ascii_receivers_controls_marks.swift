// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_non_lossy_ascii_receivers_controls_marks(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S, _ lossy: Bool) -> Data? {
        s.data(using: .nonLossyASCII, allowLossyConversion: lossy)
    }
    let text = "\u{1}\u{301}\t\u{308}\\\u{301}\u{7F}\u{323}\r\n\u{303}"
    let padded = "<" + text + ">"
    let slice = padded.unicodeScalars.dropFirst().dropLast()
    let sub = Substring(slice)
    for (name, lossy) in [("strict", false), ("lossy", true)] {
        r.record(name + "String", bytes(text.data(using: .nonLossyASCII, allowLossyConversion: lossy)))
        r.record(name + "Substring", bytes(sub.data(using: .nonLossyASCII, allowLossyConversion: lossy)))
        r.record(name + "GenericString", bytes(generic(text, lossy)))
        r.record(name + "GenericSubstring", bytes(generic(sub, lossy)))
    }
}
