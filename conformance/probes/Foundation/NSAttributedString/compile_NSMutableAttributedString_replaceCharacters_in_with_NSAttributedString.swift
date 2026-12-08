// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.replaceCharacters(in:with:) taking an NSAttributedString: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_replaceCharacters_in_with_NSAttributedString(_ r: Recorder) {
    let f: (NSMutableAttributedString) -> (NSRange, NSAttributedString) -> Void = NSMutableAttributedString.replaceCharacters(in:with:)
    _ = f
    r.record("compiled", true)
}
