// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u2_container_description_two_variant(_ r: Recorder) {
    let value = AttributeContainer.languageIdentifier("it").replacementIndex(2)
    r.record("description", String(describing: value))
}
