// SPDX-License-Identifier: Apache-2.0
// U23: isEqual(_:) of an attributed string "abc" with nil.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u23_isequal_nil(_ r: Recorder) {
    r.record("equal", NSAttributedString(string: "abc").isEqual(nil))
}
