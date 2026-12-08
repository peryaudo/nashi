// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.Key.init(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_Key_init(_ r: Recorder) {
    let f: (String) -> NSAttributedString.Key = NSAttributedString.Key.init(_:)
    _ = f
    r.record("compiled", true)
}
