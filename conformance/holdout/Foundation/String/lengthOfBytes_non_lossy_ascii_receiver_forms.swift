// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_non_lossy_ascii_receiver_forms(_ r: Recorder) {
    func genericLength<S: StringProtocol>(_ s: S) -> Int {
        s.lengthOfBytes(using: .nonLossyASCII)
    }
    func genericCount<S: StringProtocol>(_ s: S, _ lossy: Bool) -> Int? {
        s.data(using: .nonLossyASCII, allowLossyConversion: lossy)?.count
    }
    let text = "\\\u{FC}\u{4E2D}\u{1F30D}k\\"
    let slice = ("[" + text + "]]").dropFirst().dropLast(2)
    r.record("lengthString", text.lengthOfBytes(using: .nonLossyASCII))
    r.record("lengthSubstring", slice.lengthOfBytes(using: .nonLossyASCII))
    r.record("lengthGenericString", genericLength(text))
    r.record("lengthGenericSubstring", genericLength(slice))
    for (name, lossy) in [("strict", false), ("lossy", true)] {
        r.record(name + "String", text.data(using: .nonLossyASCII, allowLossyConversion: lossy)?.count)
        r.record(name + "Substring", slice.data(using: .nonLossyASCII, allowLossyConversion: lossy)?.count)
        r.record(name + "GenericString", genericCount(text, lossy))
        r.record(name + "GenericSubstring", genericCount(slice, lossy))
    }
}
