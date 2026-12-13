// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_plist_encode_xml_simple(_ r: Recorder) {
    let enc = PropertyListEncoder()
    enc.outputFormat = .xml
    let data = try! enc.encode(DateComponents(year: 2024, month: 3))
    r.record("xml", String(data: data, encoding: .utf8)!)
}
