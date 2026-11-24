// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_numeric_signs_and_points(_ r: Recorder) {
    r.record("negative", "-2".compare("-1", options: .numeric).rawValue)
    r.record("decimal", "1.5".compare("1.10", options: .numeric).rawValue)
}
