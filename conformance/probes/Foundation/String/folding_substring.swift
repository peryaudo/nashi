// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_substring(_ r: Recorder) {
    let slice = "__R\u{C9}SUM\u{C9}".dropFirst(2)
    r.record("value", slice.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil))
}
