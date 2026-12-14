// SPDX-License-Identifier: Apache-2.0
// U29: copy() of a formatter with every property changed.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_copy_keeps_properties(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.formattingContext = .standalone
    f.countStyle = .binary
    f.allowsNonnumericFormatting = false
    f.includesActualByteCount = true
    f.isAdaptive = false
    f.allowedUnits = [.useKB, .useMB]
    f.includesCount = false
    f.includesUnit = false
    f.zeroPadsFractionDigits = true
    guard let copy = f.copy() as? ByteCountFormatter else {
        r.record("isFormatter", false)
        return
    }
    r.record("isFormatter", true)
    r.record("distinct", copy !== f)
    do {
        let f = copy
        r.record("properties", [String(f.formattingContext.rawValue), String(f.countStyle.rawValue), String(f.allowsNonnumericFormatting), String(f.includesActualByteCount), String(f.isAdaptive), String(f.allowedUnits.rawValue), String(f.includesCount), String(f.includesUnit), String(f.zeroPadsFractionDigits)])
    }
}
