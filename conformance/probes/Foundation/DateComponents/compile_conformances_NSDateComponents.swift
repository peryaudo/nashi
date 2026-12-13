// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_conformances_NSDateComponents(_ r: Recorder) {
    func need<T: NSCopying & NSCoding & NSSecureCoding>(_: T.Type) -> Bool { true }
    r.record("conforms", need(NSDateComponents.self))
}
