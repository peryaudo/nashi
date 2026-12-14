// SPDX-License-Identifier: Apache-2.0
// The settings of a formatter after a keyed archive round trip.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_archive_keeps_properties(_ r: Recorder) {
    let original = ByteCountFormatter()
    original.formattingContext = .standalone
    original.countStyle = .binary
    original.allowsNonnumericFormatting = false
    original.includesActualByteCount = true
    original.isAdaptive = false
    original.allowedUnits = [.useKB, .useMB]
    original.includesCount = false
    original.includesUnit = false
    original.zeroPadsFractionDigits = true
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: false)
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        unarchiver.requiresSecureCoding = false
        let decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey)
        unarchiver.finishDecoding()
        guard let f = decoded as? ByteCountFormatter else {
            r.record("isFormatter", false)
            return
        }
        r.record("isFormatter", true)
        r.record("distinct", f !== original)
        r.record("properties", [String(f.formattingContext.rawValue), String(f.countStyle.rawValue), String(f.allowsNonnumericFormatting), String(f.includesActualByteCount), String(f.isAdaptive), String(f.allowedUnits.rawValue), String(f.includesCount), String(f.includesUnit), String(f.zeroPadsFractionDigits)])
    } catch {
        r.record("threw", true)
    }
}
