// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_string_basic(_ r: Recorder) {
    r.record("parts", "red, green, blue".components(separatedBy: ", "))
}
