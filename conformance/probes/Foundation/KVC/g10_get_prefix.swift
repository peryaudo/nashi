// SPDX-License-Identifier: Apache-2.0
// G7: key k with only getK finds the method.
import Foundation
import ProbeKit

private final class GetOnly: NSObject {
    @objc func getK() -> Int { 11 }
}

func probe_Foundation_KVC_g10_get_prefix(_ r: Recorder) {
    r.record("value", GetOnly().value(forKey: "k") as? Int)
}
