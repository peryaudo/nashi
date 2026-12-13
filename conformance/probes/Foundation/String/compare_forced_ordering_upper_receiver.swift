// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_forced_ordering_upper_receiver(_ r: Recorder) {
    let options: String.CompareOptions = [.caseInsensitive, .forcedOrdering]
    r.record("upperFirst", "MIX".compare("mix", options: options).rawValue)
    r.record("oneLetter", "Abd".compare("abd", options: options).rawValue)
    r.record("insensitiveOnly", "MIX".compare("mix", options: .caseInsensitive).rawValue)
}
