// SPDX-License-Identifier: Apache-2.0
// U23: isEqual(_:) of an attributed string "1" with NSNumber(value: 1).
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u23_isequal_number(_ r: Recorder) {
    r.record("equal", NSAttributedString(string: "1").isEqual(NSNumber(value: 1)))
}
