// SPDX-License-Identifier: Apache-2.0
// U39: other names in an error's user info cast to resource keys.
import Foundation
import ProbeKit

private func names(_ keys: [URLResourceKey]?) -> Any {
    guard let keys else { return "castFailed" }
    return keys.map { $0.rawValue }
}

private func stored(_ value: Any) -> Any? {
    NSError(domain: "probe", code: 1, userInfo: ["value": value]).userInfo["value"]
}

func probe_Foundation_FileManager_URLResourceKey_bridge_other(_ r: Recorder) {
    let value = stored(["NSURLFileSizeKey", "NSURLIsHiddenKey", "NSURLFileSizeKey"])
    r.record("keys", names(value as? [URLResourceKey]))
}
