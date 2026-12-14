// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_supportsSecureCoding(_ r: Recorder) {
    let supports: Bool = NSAttributedString.supportsSecureCoding
    _ = supports
    r.record("compiled", true)
}
