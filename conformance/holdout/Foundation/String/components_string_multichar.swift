// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_string_multichar(_ r: Recorder) {
    r.record("parts", "1::2::3".components(separatedBy: "::"))
}
