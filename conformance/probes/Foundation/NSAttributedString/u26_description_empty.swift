// SPDX-License-Identifier: Apache-2.0
// U26: description of an empty attributed string.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u26_description_empty(_ r: Recorder) {
    r.record("text", NSAttributedString(string: "").description)
}
