// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_numeric(_ r: Recorder) {
    r.record("plain", "file9".compare("file10").rawValue)
    r.record("numeric", "file9".compare("file10", options: .numeric).rawValue)
}
