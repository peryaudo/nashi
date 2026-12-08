// SPDX-License-Identifier: Apache-2.0
// O1: the empty option set is empty and differs from .reverse.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_o1_empty(_ r: Recorder) {
    let o: NSAttributedString.EnumerationOptions = []
    r.record("empty", o.isEmpty)
    r.record("equal_reverse", o == .reverse)
}
