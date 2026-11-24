// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_numeric_embedded(_ r: Recorder) {
    r.record("value", "v2.10".compare("v2.9", options: .numeric).rawValue)
    r.record("plain", "v2.10".compare("v2.9").rawValue)
}
