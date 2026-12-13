// SPDX-License-Identifier: Apache-2.0
// U29 under the pinned zone.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_json_encode_current_zones(_ r: Recorder) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    r.record("autoupdating", String(data: try! encoder.encode(TimeZone.autoupdatingCurrent), encoding: .utf8)!)
    r.record("current", String(data: try! encoder.encode(TimeZone.current), encoding: .utf8)!)
}
