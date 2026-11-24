// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_members_on_substring_slices(_ r: Recorder) {
    let slice: Substring = "padded text here".dropFirst(7)
    let trimmed: String = slice.trimmingCharacters(in: .whitespaces)
    let parts: [String] = slice.components(separatedBy: " ")
    let folded: String = slice.folding(options: .caseInsensitive, locale: nil)
    let size: Int = slice.lengthOfBytes(using: .utf8)
    _ = (trimmed, parts, folded, size)
    r.record("compiled", true)
}
