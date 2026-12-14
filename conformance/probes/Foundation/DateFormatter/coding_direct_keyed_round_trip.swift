// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_coding_direct_keyed_round_trip(_ r: Recorder) {
    let archive = NSKeyedArchiver(requiringSecureCoding: false)
    DateFormatter().encode(with: archive)
    archive.finishEncoding()
    do {
        let coder = try NSKeyedUnarchiver(forReadingFrom: archive.encodedData)
        coder.requiresSecureCoding = false
        let formatter = DateFormatter(coder: coder)
        r.record("decoded", formatter != nil)
        r.record("dateStyle", formatter.map { Int($0.dateStyle.rawValue) })
        r.record("timeStyle", formatter.map { Int($0.timeStyle.rawValue) })
    } catch {
        r.record("threw", true)
    }
}
