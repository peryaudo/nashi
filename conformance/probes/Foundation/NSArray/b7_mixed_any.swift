// SPDX-License-Identifier: Apache-2.0
// B7: [1, "a", 2.5] as [Any] as NSArray: the classes of the three elements.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b7_mixed_any(_ r: Recorder) {
    let a = [1, "a", 2.5] as [Any] as NSArray
    r.record("is_number", (0..<a.count).map { a.object(at: $0) is NSNumber })
    r.record("is_string", (0..<a.count).map { a.object(at: $0) is NSString })
}
