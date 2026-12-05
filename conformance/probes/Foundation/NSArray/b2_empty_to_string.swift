// SPDX-License-Identifier: Apache-2.0
// B2: an empty NSArray cast as? [String]: non-nil and empty.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b2_empty_to_string(_ r: Recorder) {
    let x = NSArray() as? [String]
    r.record("non_nil", x != nil)
    r.record("empty", x?.isEmpty)
}
