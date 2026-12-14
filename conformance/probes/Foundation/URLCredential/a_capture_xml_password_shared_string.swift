// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_capture_xml_password_shared_string(_ r: Recorder) {
    let text = "shared-value"
    let value = URLCredential(user: text, password: text, persistence: .forSession)
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(value, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    r.record("archiveXML", String(data: archiver.encodedData, encoding: .utf8))
}
