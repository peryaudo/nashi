// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_non_lossy_ascii_receivers_boundaries_other(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S, _ lossy: Bool) -> Data? {
        s.data(using: .nonLossyASCII, allowLossyConversion: lossy)
    }
    let text = "\u{2}\u{30A}\\n\u{1E}\u{81}\u{327}\u{BF}\u{C0}o\u{302}\u{FE}\u{101}\u{7F}"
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
