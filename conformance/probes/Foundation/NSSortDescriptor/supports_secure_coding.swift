// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_supports_secure_coding(_ r: Recorder) {
    r.record("supported", NSSortDescriptor.supportsSecureCoding)
}
