// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_bridge_from_object_flags(_ r: Recorder) {
    let never = NSDateComponents(); never.year = 1
    let off = NSDateComponents(); off.isLeapMonth = false
    let on = NSDateComponents(); on.isLeapMonth = true
    r.record("never", (never as DateComponents).isLeapMonth)
    r.record("false", (off as DateComponents).isLeapMonth)
    r.record("true", (on as DateComponents).isLeapMonth)
    let rep = NSDateComponents(); rep.isRepeatedDay = false
    r.record("repeatedFalse", (rep as DateComponents).isRepeatedDay)
}
