// SPDX-License-Identifier: Apache-2.0
// U18.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_current_equality_with_autoupdating(_ r: Recorder) {
    let current = TimeZone.current
    let auto = TimeZone.autoupdatingCurrent
    r.record("currentItself", current == TimeZone.current)
    r.record("autoItself", auto == TimeZone.autoupdatingCurrent)
    r.record("currentAuto", current == auto)
    r.record("autoNamed", auto == TimeZone(identifier: current.identifier)!)
    r.record("currentHash", current.hashValue == TimeZone.current.hashValue)
    r.record("autoHash", auto.hashValue == TimeZone.autoupdatingCurrent.hashValue)
}
