// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u1_string_description_linked(_ r: Recorder) {
    let value = AttributedString(
        "abc", attributes: AttributeContainer[dynamicMember: \.link](URL(string: "https://example.test/a")!))
    r.record("description", String(describing: value))
}
