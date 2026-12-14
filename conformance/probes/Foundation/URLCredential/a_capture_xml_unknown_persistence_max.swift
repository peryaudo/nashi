// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_capture_xml_unknown_persistence_max(_ r: Recorder) {
    guard let persistence = URLCredential.Persistence(rawValue: UInt.max) else {
        r.record("archiveXML", nil as String?)
        return
    }
    let credential = URLCredential(user: "archive-user", password: "fixture-password", persistence: persistence)
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(credential, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    r.record("archiveXML", String(data: archiver.encodedData, encoding: .utf8))
}
