// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_bridge(_ r: Recorder) {
    let value = TimeZone(secondsFromGMT: -20700)!
    let object = value as NSTimeZone
    r.record("name", object.name)
    r.record("back", (object as TimeZone) == value)
    r.record("cast", ((object as Any) as? TimeZone)?.identifier)
    r.record("hashableEqual", AnyHashable(value) == AnyHashable(NSTimeZone(forSecondsFromGMT: -20700)))
    r.record("hashableDifferent", AnyHashable(value) == AnyHashable(NSTimeZone(name: "Europe/Paris")!))
    let set: Set<AnyHashable> = [value, object, NSTimeZone(name: "Europe/Paris")!, TimeZone(identifier: "Europe/Paris")!]
    r.record("setCount", set.count)
}
