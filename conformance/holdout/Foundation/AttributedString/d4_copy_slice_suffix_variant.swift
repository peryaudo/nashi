// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d4_copy_slice_suffix_variant(_ r: Recorder) {
    let attributes = AttributeContainer.languageIdentifier("en")
    let base = AttributedString("🙂oo", attributes: attributes)
    let middle = base.index(afterCharacter: base.startIndex)
    let value = AttributedString(base[middle...])
    r.record("characters", String(value.characters))
    r.record("language", value.languageIdentifier)
}
