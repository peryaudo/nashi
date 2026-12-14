// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u13_empty_read_assign_variant(_ r: Recorder) {
    var value = AttributedString(
        "", attributes: AttributeContainer[dynamicMember: \.languageIdentifier]("en"))
    value.languageIdentifier = "it"
    r.record("language", value.languageIdentifier)
}
