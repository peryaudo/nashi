// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_capture_xml_persistence_int_max_minus_one(_ r: Recorder) {
    let rawValue = UInt(Int.max) - 1
    let persistence = URLCredential.Persistence(rawValue: rawValue)
    guard let persistence else {
        r.record("archiveXML", nil as String?)
        return
    }
    let value = URLCredential(user: "archive-user", password: "fixture-password", persistence: persistence)
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(value, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    r.record("archiveXML", String(data: archiver.encodedData, encoding: .utf8))
}
