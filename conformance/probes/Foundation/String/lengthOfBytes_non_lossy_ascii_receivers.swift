// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_non_lossy_ascii_receivers(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func genericLength<S: StringProtocol>(_ s: S) -> Int {
        s.lengthOfBytes(using: .nonLossyASCII)
    }
    func genericData<S: StringProtocol>(_ s: S, _ lossy: Bool) -> Data? {
        s.data(using: .nonLossyASCII, allowLossyConversion: lossy)
    }
    let text = "a\u{E9}\u{3042}\\\u{1F600}"
    let slice = ("<<" + text + ">").dropFirst(2).dropLast()
    r.record("lengthString", text.lengthOfBytes(using: .nonLossyASCII))
    r.record("lengthSubstring", slice.lengthOfBytes(using: .nonLossyASCII))
    r.record("lengthGenericString", genericLength(text))
    r.record("lengthGenericSubstring", genericLength(slice))
    for (name, lossy) in [("strict", false), ("lossy", true)] {
        r.record(name + "String", bytes(text.data(using: .nonLossyASCII, allowLossyConversion: lossy)))
        r.record(name + "Substring", bytes(slice.data(using: .nonLossyASCII, allowLossyConversion: lossy)))
        r.record(name + "GenericString", bytes(genericData(text, lossy)))
        r.record(name + "GenericSubstring", bytes(genericData(slice, lossy)))
    }
}
