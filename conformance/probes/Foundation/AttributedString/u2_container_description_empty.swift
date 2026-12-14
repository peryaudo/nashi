// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u2_container_description_empty(_ r: Recorder) {
    let value = AttributeContainer()
    r.record("description", String(describing: value))
}
