// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d2_init_substring_alternate(_ r: Recorder) {
    let attributes = AttributeContainer.languageIdentifier("en")
    let text = "!🙂na"
    let value = AttributedString(text.dropFirst(), attributes: attributes)
    r.record("characters", String(value.characters))
    r.record("language", value.languageIdentifier)
}
