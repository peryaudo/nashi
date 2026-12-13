// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_current_relations(_ r: Recorder) {
    let auto = TimeZone.autoupdatingCurrent
    let system = NSTimeZone.system
    r.record("autoIdentifier", auto.identifier)
    r.record("autoEqualsSystem", auto == system)
    r.record("localEqualsCurrent", NSTimeZone.local == TimeZone.current)
    r.record("defaultEqualsCurrent", NSTimeZone.default == TimeZone.current)
    r.record("setCount", Set([auto, NSTimeZone.local, system, TimeZone.current]).count)
}
