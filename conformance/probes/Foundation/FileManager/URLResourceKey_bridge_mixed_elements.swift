// SPDX-License-Identifier: Apache-2.0
// U39: an array holding a number beside a name cast to resource keys.
import Foundation
import ProbeKit

private func names(_ keys: [URLResourceKey]?) -> Any {
    guard let keys else { return "castFailed" }
    return keys.map { $0.rawValue }
}

private func stored(_ value: Any) -> Any? {
    NSError(domain: "probe", code: 1, userInfo: ["value": value]).userInfo["value"]
}

func probe_Foundation_FileManager_URLResourceKey_bridge_mixed_elements(_ r: Recorder) {
    let mixed: [Any] = ["NSURLNameKey", 1]
    r.record("keys", names(stored(mixed) as? [URLResourceKey]))
}
