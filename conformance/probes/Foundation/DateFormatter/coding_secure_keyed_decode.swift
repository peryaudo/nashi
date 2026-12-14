// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_coding_secure_keyed_decode(_ r: Recorder) {
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: DateFormatter(), requiringSecureCoding: false)
        let decoder = try NSKeyedUnarchiver(forReadingFrom: data)
        decoder.requiresSecureCoding = true
        let decoded = try decoder.decodeTopLevelObject(of: [DateFormatter.self], forKey: NSKeyedArchiveRootObjectKey)
        r.record("outcome", decoded is DateFormatter ? "decoded" : "no formatter")
    } catch {
        r.record("outcome", "threw")
    }
}
