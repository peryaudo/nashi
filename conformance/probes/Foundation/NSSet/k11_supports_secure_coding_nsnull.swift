// SPDX-License-Identifier: Apache-2.0
// K11: whether NSNull.supportsSecureCoding builds; its value.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_k11_supports_secure_coding_nsnull(_ r: Recorder) {
    r.record("supports", NSNull.supportsSecureCoding)
}
