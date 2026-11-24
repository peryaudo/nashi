// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formattingContext_spellOut_list_item(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .spellOut
    f.formattingContext = .listItem
    let item = f.string(from: 57)
    f.formattingContext = .standalone
    let alone = f.string(from: 57)
    r.record("strings", [item, alone])
}
