// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_supports_secure_coding_instance(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: nil, ascending: true)
    r.record("supported", type(of: descriptor).supportsSecureCoding)
}
