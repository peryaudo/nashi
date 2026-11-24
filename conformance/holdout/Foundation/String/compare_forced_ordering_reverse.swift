// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_forced_ordering_reverse(_ r: Recorder) {
    r.record("value", "ABC".compare("abc", options: [.caseInsensitive, .forcedOrdering]).rawValue)
}
