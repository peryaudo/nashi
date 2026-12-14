// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u1_string_description_empty(_ r: Recorder) {
    let value = AttributedString()
    r.record("description", String(describing: value))
}
