// SPDX-License-Identifier: Apache-2.0
// U35.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_bridge_any_hashable(_ r: Recorder) {
    let value = AnyHashable(TimeZone(identifier: "Asia/Tokyo")!)
    let object = AnyHashable(NSTimeZone(name: "Asia/Tokyo")!)
    r.record("equal", value == object)
    r.record("sameHash", value.hashValue == object.hashValue)
    r.record("setCount", Set([value, object]).count)
}
