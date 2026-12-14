// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u2_container_description_two(_ r: Recorder) {
    let value = AttributeContainer.languageIdentifier("en").replacementIndex(2)
    r.record("description", String(describing: value))
}
