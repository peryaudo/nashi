// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_capture_xml_host(_ r: Recorder) {
    let value = URLProtectionSpace(host: "archive.example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "members", authenticationMethod: nil)
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(value, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    r.record("archiveXML", String(data: archiver.encodedData, encoding: .utf8))
}
