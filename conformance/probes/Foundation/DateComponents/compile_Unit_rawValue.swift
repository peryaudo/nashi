// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_Unit_rawValue(_ r: Recorder) {
    let path: KeyPath<NSCalendar.Unit, UInt> = \NSCalendar.Unit.rawValue
    _ = path
    r.record("compiled", true)
}
