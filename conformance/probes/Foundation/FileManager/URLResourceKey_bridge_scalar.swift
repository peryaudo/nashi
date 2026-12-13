// SPDX-License-Identifier: Apache-2.0
// U39: a single stored string cast to a resource key and back.
import Foundation
import ProbeKit

private func names(_ keys: [URLResourceKey]?) -> Any {
    guard let keys else { return "castFailed" }
    return keys.map { $0.rawValue }
}

private func stored(_ value: Any) -> Any? {
    NSError(domain: "probe", code: 1, userInfo: ["value": value]).userInfo["value"]
}

func probe_Foundation_FileManager_URLResourceKey_bridge_scalar(_ r: Recorder) {
    let value = stored("NSURLIsPackageKey")
    r.record("key", (value as? URLResourceKey).map { $0.rawValue as Any } ?? "castFailed")
    let key = stored(URLResourceKey.isPackageKey)
    r.record("string", (key as? String).map { $0 as Any } ?? "castFailed")
}
