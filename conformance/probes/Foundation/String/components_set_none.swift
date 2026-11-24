// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_set_none(_ r: Recorder) {
    r.record("parts", "plain".components(separatedBy: CharacterSet(charactersIn: ",")))
}
