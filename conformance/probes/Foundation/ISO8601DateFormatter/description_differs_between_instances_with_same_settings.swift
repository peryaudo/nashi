// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_description_differs_between_instances_with_same_settings(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    let other = ISO8601DateFormatter()
    r.record("differs", f.description != other.description)
}
