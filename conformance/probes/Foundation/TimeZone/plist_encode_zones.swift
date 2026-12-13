// SPDX-License-Identifier: Apache-2.0
// U31.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_plist_encode_zones(_ r: Recorder) {
    let encoder = PropertyListEncoder()
    encoder.outputFormat = .xml
    r.record("tokyo", String(data: try! encoder.encode(TimeZone(identifier: "Asia/Tokyo")!), encoding: .utf8)!)
    r.record("autoupdating", String(data: try! encoder.encode(TimeZone.autoupdatingCurrent), encoding: .utf8)!)
}
