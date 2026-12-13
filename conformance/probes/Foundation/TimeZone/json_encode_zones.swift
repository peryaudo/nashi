// SPDX-License-Identifier: Apache-2.0
// U29.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_json_encode_zones(_ r: Recorder) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    r.record("tokyo", String(data: try! encoder.encode(TimeZone(identifier: "Asia/Tokyo")!), encoding: .utf8)!)
    r.record("gmt", String(data: try! encoder.encode(TimeZone(identifier: "GMT")!), encoding: .utf8)!)
    r.record("hour", String(data: try! encoder.encode(TimeZone(secondsFromGMT: 3600)!), encoding: .utf8)!)
}
