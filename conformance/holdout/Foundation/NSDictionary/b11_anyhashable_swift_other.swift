// SPDX-License-Identifier: Apache-2.0
// B11: the AnyHashable of an NSDictionary (_toCustomAnyHashable()): equality with a Swift dictionary's, and its base.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_b11_anyhashable_swift_other(_ r: Recorder) {
    let d = NSDictionary(object: num(5), forKey: str("q"))
    let wrapped = AnyHashable(d)
    r.record("equals_swift", wrapped == AnyHashable(["q": 5] as [AnyHashable: AnyHashable]))
    let base: Any = wrapped.base
    r.record("base_is_swift_dictionary", base is [AnyHashable: AnyHashable])
    r.record("base_is_nsdictionary", base is NSDictionary)
}
