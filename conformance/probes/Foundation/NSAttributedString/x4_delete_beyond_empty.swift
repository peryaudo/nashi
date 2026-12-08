// SPDX-License-Identifier: Apache-2.0
// X4: deleteCharacters(in: location 7, length 0) on "abcdef": the string (may end the process).
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_x4_delete_beyond_empty(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcdef")
    m.deleteCharacters(in: rg(7, 0))
    r.record("string", m.string)
}
