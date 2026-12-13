// SPDX-License-Identifier: Apache-2.0
// U39: stored resource keys cast back to strings.
import Foundation
import ProbeKit

private func names(_ keys: [URLResourceKey]?) -> Any {
    guard let keys else { return "castFailed" }
    return keys.map { $0.rawValue }
}

private func stored(_ value: Any) -> Any? {
    NSError(domain: "probe", code: 1, userInfo: ["value": value]).userInfo["value"]
}

func probe_Foundation_FileManager_URLResourceKey_bridge_to_strings(_ r: Recorder) {
    let value = stored([URLResourceKey.isPackageKey])
    r.record("strings", (value as? [String]).map { $0 as Any } ?? "castFailed")
    r.record("keys", names(value as? [URLResourceKey]))
}
