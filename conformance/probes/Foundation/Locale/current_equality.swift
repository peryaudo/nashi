// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_current_equality(_ r: Recorder) {
    let cur = Locale.current
    let auto = Locale.autoupdatingCurrent
    r.record("currentSelf", cur == Locale.current)
    r.record("currentAuto", cur == auto)
    r.record("autoSelf", auto == Locale.autoupdatingCurrent)
    r.record("currentRebuilt", cur == Locale(identifier: cur.identifier))
    r.record("autoRebuilt", auto == Locale(identifier: auto.identifier))
    r.record("currentHash", cur.hashValue == Locale.current.hashValue)
    r.record("autoHash", auto.hashValue == Locale.autoupdatingCurrent.hashValue)
}
