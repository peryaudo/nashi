// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_string_leading(_ r: Recorder) {
    r.record("parts", ", x, y".components(separatedBy: ", "))
}
