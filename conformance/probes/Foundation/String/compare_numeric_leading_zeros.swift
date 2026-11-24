// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_numeric_leading_zeros(_ r: Recorder) {
    r.record("zeros", "007".compare("7", options: .numeric).rawValue)
    r.record("embedded", "a01b".compare("a1b", options: .numeric).rawValue)
    r.record("moreZeros", "a001".compare("a01", options: .numeric).rawValue)
}
