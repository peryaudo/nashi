// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.insert(_:at:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_insert_at(_ r: Recorder) {
    let f: (NSMutableAttributedString) -> (NSAttributedString, Int) -> Void = NSMutableAttributedString.insert(_:at:)
    _ = f
    r.record("compiled", true)
}
