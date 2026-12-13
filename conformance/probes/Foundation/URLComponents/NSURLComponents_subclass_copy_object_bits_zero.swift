// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_object_bits_zero(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let copied: Any = s.copy(with: nil)
    var asObject = copied as? AnyObject
    let zero = withUnsafeBytes(of: &asObject) { $0.load(as: UInt.self) == 0 }
    r.record("optionalReferenceBitsAreZero", zero)
    withExtendedLifetime((s, copied)) {}
}
