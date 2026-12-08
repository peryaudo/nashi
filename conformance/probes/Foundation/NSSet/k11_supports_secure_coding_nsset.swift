// SPDX-License-Identifier: Apache-2.0
// K11: whether NSSet.supportsSecureCoding builds; its value.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_k11_supports_secure_coding_nsset(_ r: Recorder) {
    r.record("supports", NSSet.supportsSecureCoding)
}
