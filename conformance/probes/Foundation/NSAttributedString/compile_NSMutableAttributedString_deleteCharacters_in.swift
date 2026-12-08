// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.deleteCharacters(in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_deleteCharacters_in(_ r: Recorder) {
    let f: (NSMutableAttributedString) -> (NSRange) -> Void = NSMutableAttributedString.deleteCharacters(in:)
    _ = f
    r.record("compiled", true)
}
