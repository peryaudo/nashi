// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_w11_supports_secure_coding_other(_ r: Recorder) {
    r.record("immutable", NSAttributedString.supportsSecureCoding)
    r.record("mutable", NSMutableAttributedString.supportsSecureCoding)
}
