// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u1_string_description_alternate(_ r: Recorder) {
    let value = AttributedString(
        "one", attributes: AttributeContainer[dynamicMember: \.languageIdentifier]("it").replacementIndex(5))
    r.record("description", String(describing: value))
}
