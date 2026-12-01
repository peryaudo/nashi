// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x14_utf8String_round_trip_face(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("\u{1F600}")
    let again: NSString? = withExtendedLifetime(x) { x.utf8String.flatMap { NSString(utf8String: $0) } }
    r.record("nil", again == nil)
    r.record("isEqual", again.map { x.isEqual(to: $0 as String) } ?? false)
}
