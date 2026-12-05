// SPDX-License-Identifier: Apache-2.0
// O2: NSBinarySearchingOptions(rawValue: 0) is empty and == [], and whether an unnamed bit 1 << 20 is kept.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_o2_empty_and_unnamed(_ r: Recorder) {
    let e = NSBinarySearchingOptions(rawValue: 0)
    r.record("is_empty", e.isEmpty)
    r.record("equals_empty", e == [])
    r.record("unnamed_kept", NSBinarySearchingOptions(rawValue: 1 << 20).rawValue == 1 << 20)
}
