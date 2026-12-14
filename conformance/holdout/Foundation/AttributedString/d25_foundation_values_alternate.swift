// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d25_foundation_values_alternate(_ r: Recorder) {
    let link = URL(string: "https://example.test/link")!
    let image = URL(string: "https://example.test/image")!
    var value = AttributedString(
        "abc",
        attributes: AttributeContainer[dynamicMember: \.link](link).imageURL(image)
            .alternateDescription("cat").languageIdentifier("en").replacementIndex(0))
    let middle = value.index(afterCharacter: value.startIndex)
    value[..<middle].replacementIndex = 7
    let selected = value[..<middle]
    r.record("link", selected.link?.absoluteString)
    r.record("image", selected.imageURL?.absoluteString)
    r.record("description", selected.alternateDescription)
    r.record("language", selected.languageIdentifier)
    r.record("replacement", selected.replacementIndex)
}
