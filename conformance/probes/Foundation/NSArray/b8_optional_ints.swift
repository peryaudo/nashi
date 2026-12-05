// SPDX-License-Identifier: Apache-2.0
// B8: [1, nil] as [Int?] as [Any] as NSArray: the count and whether the second element is NSNull.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b8_optional_ints(_ r: Recorder) {
    let s: [Int?] = [1, nil]
    let a = s as [Any] as NSArray
    r.record("count", a.count)
    r.record("second_is_null", a.object(at: 1) is NSNull)
}
