// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_normalization_idempotent(_ r: Recorder) {
    let text = "\u{1EC7}\u{FB01}\u{FF76}\u{FF9E} a\u{301}\u{323}"
    func twice(_ form: (String) -> String) -> Bool {
        Array(form(form(text)).unicodeScalars) == Array(form(text).unicodeScalars)
    }
    r.record("decomposedCanonical", twice { $0.decomposedStringWithCanonicalMapping })
    r.record("precomposedCanonical", twice { $0.precomposedStringWithCanonicalMapping })
    r.record("decomposedCompatibility", twice { $0.decomposedStringWithCompatibilityMapping })
    r.record("precomposedCompatibility", twice { $0.precomposedStringWithCompatibilityMapping })
}
