// SPDX-License-Identifier: Apache-2.0
// property list round trip of another path.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_codable_plist_other(_ r: Recorder) {
    let p: IndexPath = [5, 0, 7]
    let x = PropertyListEncoder()
    x.outputFormat = .xml
    let xml = try! x.encode(p)
    r.record("xml", String(decoding: xml, as: UTF8.self))
    r.record("back", Array(try! PropertyListDecoder().decode(IndexPath.self, from: xml)))
}
