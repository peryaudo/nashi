// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_strict_composed_then_musical_mark_other(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    let text = "qe\u{301}\u{1D186}\u{302}\u{301}z"
    let slice = ("[" + text + "]").dropFirst().dropLast()
    r.record("isoLatin1 string", bytes(text.data(using: .isoLatin1, allowLossyConversion: false)))
    r.record("isoLatin1 substring", bytes(slice.data(using: .isoLatin1, allowLossyConversion: false)))
    r.record("windowsCP1252 string", bytes(text.data(using: .windowsCP1252, allowLossyConversion: false)))
    r.record("windowsCP1252 substring", bytes(slice.data(using: .windowsCP1252, allowLossyConversion: false)))
    r.record("macOSRoman string", bytes(text.data(using: .macOSRoman, allowLossyConversion: false)))
    r.record("macOSRoman substring", bytes(slice.data(using: .macOSRoman, allowLossyConversion: false)))
}
