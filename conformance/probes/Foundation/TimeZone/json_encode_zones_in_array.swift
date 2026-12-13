// SPDX-License-Identifier: Apache-2.0
// U29: zones inside a container.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_json_encode_zones_in_array(_ r: Recorder) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    r.record("array", String(data: try! encoder.encode([TimeZone(identifier: "Asia/Tokyo")!, TimeZone.autoupdatingCurrent]), encoding: .utf8)!)
}
