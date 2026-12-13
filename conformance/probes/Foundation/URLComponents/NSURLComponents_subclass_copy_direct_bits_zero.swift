// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit


func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_direct_bits_zero(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    var object = s.copy(with: nil) as AnyObject
    let zero = withUnsafeBytes(of: &object) { $0.load(as: UInt.self) == 0 }
    r.record("directReferenceBitsAreZero", zero)
    withExtendedLifetime(s) {}
}
