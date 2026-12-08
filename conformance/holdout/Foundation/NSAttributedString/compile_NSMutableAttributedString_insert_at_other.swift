// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.insert(_:at:), in another form than the public probe compile_NSMutableAttributedString_insert_at.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_insert_at_other(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "xyz")
    m.insert(NSAttributedString(string: "w"), at: 1)
    r.record("compiled", true)
}
