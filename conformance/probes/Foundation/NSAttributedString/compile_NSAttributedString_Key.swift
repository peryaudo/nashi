// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.Key: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_Key(_ r: Recorder) {
    let k: NSAttributedString.Key = NSAttributedString.Key("a")
    _ = k
    r.record("compiled", true)
}
