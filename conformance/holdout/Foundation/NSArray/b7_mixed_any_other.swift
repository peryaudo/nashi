// SPDX-License-Identifier: Apache-2.0
// B7: ["x", 3, true, "y"] as [Any] as NSArray: the classes of the four elements.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b7_mixed_any_other(_ r: Recorder) {
    let a = ["x", 3, true, "y"] as [Any] as NSArray
    r.record("is_number", (0..<a.count).map { a.object(at: $0) is NSNumber })
    r.record("is_string", (0..<a.count).map { a.object(at: $0) is NSString })
}
