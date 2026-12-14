// SPDX-License-Identifier: Apache-2.0
// The output of a decoded formatter with output-changing settings.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_archive_formats_alike(_ r: Recorder) {
    let original = ByteCountFormatter()
    original.countStyle = .binary
    original.allowedUnits = [.useKB, .useMB]
    original.allowsNonnumericFormatting = false
    original.includesActualByteCount = true
    original.zeroPadsFractionDigits = true
    let counts: [Int64] = [0, 1500, 1_572_864]
    r.record("original", counts.map { original.string(fromByteCount: $0) })
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: false)
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        unarchiver.requiresSecureCoding = false
        let decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? ByteCountFormatter
        unarchiver.finishDecoding()
        guard let f = decoded else {
            r.record("isFormatter", false)
            return
        }
        r.record("decoded", counts.map { f.string(fromByteCount: $0) })
    } catch {
        r.record("threw", true)
    }
}
