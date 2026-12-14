// SPDX-License-Identifier: Apache-2.0
// Settings and output after a keyed archive round trip.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_archive_settings(_ r: Recorder) {
    let original = ByteCountFormatter()
    original.formattingContext = .listItem
    original.countStyle = .memory
    original.allowedUnits = [.useMB, .useGB]
    original.isAdaptive = false
    original.includesActualByteCount = true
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
        r.record("properties", [String(f.formattingContext.rawValue), String(f.countStyle.rawValue), String(f.allowsNonnumericFormatting), String(f.includesActualByteCount), String(f.isAdaptive), String(f.allowedUnits.rawValue), String(f.includesCount), String(f.includesUnit), String(f.zeroPadsFractionDigits)])
        r.record("text", [f.string(fromByteCount: 3_000_000), f.string(fromByteCount: 5_000_000_000)])
    } catch {
        r.record("threw", true)
    }
}
