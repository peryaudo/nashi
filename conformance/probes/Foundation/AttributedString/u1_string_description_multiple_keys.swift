// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u1_string_description_multiple_keys(_ r: Recorder) {
    let value = AttributedString(
        "two", attributes: AttributeContainer[dynamicMember: \.languageIdentifier]("fr").replacementIndex(3))
    r.record("description", String(describing: value))
}
