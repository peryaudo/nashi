// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_string_odd_overlap(_ r: Recorder) {
    r.record("parts", "ababa".components(separatedBy: "aba"))
}
