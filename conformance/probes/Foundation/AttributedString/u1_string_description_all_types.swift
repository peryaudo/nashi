// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u1_string_description_all_types(_ r: Recorder) {
    let value = AttributedString(
        "all",
        attributes: AttributeContainer[dynamicMember: \.link](URL(string: "https://example.test/a")!)
            .imageURL(
                URL(string: "https://example.test/a")!
            ).alternateDescription("image").replacementIndex(2).languageIdentifier("en"))
    r.record("description", String(describing: value))
}
