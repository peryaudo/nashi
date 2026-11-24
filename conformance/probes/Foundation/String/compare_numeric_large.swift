// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_numeric_large(_ r: Recorder) {
    let left = "n100000000000000000000000001"
    let right = "n100000000000000000000000002"
    r.record("value", left.compare(right, options: .numeric).rawValue)
    r.record("longerNumber", "n99999999999999999999".compare("n100000000000000000000", options: .numeric).rawValue)
}
