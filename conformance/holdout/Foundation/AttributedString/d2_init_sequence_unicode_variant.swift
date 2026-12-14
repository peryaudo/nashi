// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d2_init_sequence_unicode_variant(_ r: Recorder) {
    let attributes = AttributeContainer.languageIdentifier("en")
    let text = "!👩‍🚀e\u{301}"
    let value = AttributedString(Array(text), attributes: attributes)
    r.record("characters", String(value.characters))
    r.record("language", value.languageIdentifier)
}
