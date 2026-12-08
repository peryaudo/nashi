// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.isEqual(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_isEqual_to(_ r: Recorder) {
    let f: (NSAttributedString) -> (NSAttributedString) -> Bool = NSAttributedString.isEqual(to:)
    _ = f
    r.record("compiled", true)
}
