// SPDX-License-Identifier: Apache-2.0
// property list encoding of [1, 2].
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_codable_plist_xml_and_binary(_ r: Recorder) {
    let p: IndexPath = [1, 2]
    let x = PropertyListEncoder()
    x.outputFormat = .xml
    let xml = try! x.encode(p)
    let b = PropertyListEncoder()
    b.outputFormat = .binary
    let bin = try! b.encode(p)
    let d = PropertyListDecoder()
    r.record("xml", String(decoding: xml, as: UTF8.self))
    r.record("xmlBack", Array(try! d.decode(IndexPath.self, from: xml)))
    r.record("binaryBack", Array(try! d.decode(IndexPath.self, from: bin)))
}
