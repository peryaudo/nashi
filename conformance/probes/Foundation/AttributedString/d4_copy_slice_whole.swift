// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d4_copy_slice_whole(_ r: Recorder) {
    let attributes = AttributeContainer.languageIdentifier("en")
    let base = AttributedString("abc", attributes: attributes)
    let middle = base.index(afterCharacter: base.startIndex)
    let value = AttributedString(base[base.startIndex..<base.endIndex])
    r.record("characters", String(value.characters))
    r.record("language", value.languageIdentifier)
}
