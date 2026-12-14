// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u13_empty_read_initial(_ r: Recorder) {
    var value = AttributedString(
        "", attributes: AttributeContainer[dynamicMember: \.languageIdentifier]("en"))

    r.record("language", value.languageIdentifier)
}
