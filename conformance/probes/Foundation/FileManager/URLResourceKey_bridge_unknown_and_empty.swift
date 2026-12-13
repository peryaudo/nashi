// SPDX-License-Identifier: Apache-2.0
// U39: an unregistered name and an empty array cast to resource keys.
import Foundation
import ProbeKit

private func names(_ keys: [URLResourceKey]?) -> Any {
    guard let keys else { return "castFailed" }
    return keys.map { $0.rawValue }
}

private func stored(_ value: Any) -> Any? {
    NSError(domain: "probe", code: 1, userInfo: ["value": value]).userInfo["value"]
}

func probe_Foundation_FileManager_URLResourceKey_bridge_unknown_and_empty(_ r: Recorder) {
    r.record("unknown", names(stored(["NashiNoSuchKey"]) as? [URLResourceKey]))
    r.record("empty", names(stored([String]()) as? [URLResourceKey]))
}
