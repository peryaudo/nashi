// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u2_container_description_one(_ r: Recorder) {
    let value = AttributeContainer.replacementIndex(1)
    r.record("description", String(describing: value))
}
