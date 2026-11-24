// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_string_only_separators(_ r: Recorder) {
    r.record("parts", "::::".components(separatedBy: "::"))
}
