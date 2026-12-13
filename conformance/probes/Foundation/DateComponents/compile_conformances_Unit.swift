// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_conformances_Unit(_ r: Recorder) {
    func need<T: OptionSet & Sendable>(_: T.Type) -> Bool { true }
    r.record("conforms", need(NSCalendar.Unit.self))
}
