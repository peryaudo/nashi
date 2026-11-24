// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_set_non_bmp_only(_ r: Recorder) {
    let set = CharacterSet(charactersIn: "\u{1F680}")
    r.record("parts", "\u{1F680}\u{1F680}".components(separatedBy: set))
}
