// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u11_replace_matching_alternate(_ r: Recorder) {
    var value = AttributedString("abc", attributes: .languageIdentifier("en").replacementIndex(1))
    let required = AttributeContainer.replacementIndex(1)
    value.replaceAttributes(required, with: .languageIdentifier("ja"))
    r.record("language", value.languageIdentifier)
    r.record("index", value.replacementIndex)
}
