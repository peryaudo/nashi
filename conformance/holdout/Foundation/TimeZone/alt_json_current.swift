// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_json_current(_ r: Recorder) {
    struct Box: Codable {
        var first: TimeZone
        var second: TimeZone?
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try! encoder.encode(Box(first: NSTimeZone.local, second: NSTimeZone.system))
    r.record("json", String(data: data, encoding: .utf8)!)
    let back = try! JSONDecoder().decode(Box.self, from: data)
    r.record("firstAutoupdating", back.first == TimeZone.autoupdatingCurrent)
    r.record("secondIdentifier", back.second?.identifier)
}
