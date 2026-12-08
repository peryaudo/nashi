// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_any_payload_zero(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    var copied: Any = s.copy(with: nil)
    let zero = withUnsafeBytes(of: &copied) { $0.load(as: UInt.self) == 0 }
    r.record("payloadWordIsZero", zero)
    withExtendedLifetime((s, copied)) {}
}
