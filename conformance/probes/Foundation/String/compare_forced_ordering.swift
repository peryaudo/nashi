// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_forced_ordering(_ r: Recorder) {
    r.record("insensitiveOnly", "aaa".compare("AAA", options: .caseInsensitive).rawValue)
    r.record("forced", "aaa".compare("AAA", options: [.caseInsensitive, .forcedOrdering]).rawValue)
}
