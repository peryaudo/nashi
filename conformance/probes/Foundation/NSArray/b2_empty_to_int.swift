// SPDX-License-Identifier: Apache-2.0
// B2: an empty NSArray cast as? [Int]: non-nil and empty.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b2_empty_to_int(_ r: Recorder) {
    let x = NSArray() as? [Int]
    r.record("non_nil", x != nil)
    r.record("empty", x?.isEmpty)
}
