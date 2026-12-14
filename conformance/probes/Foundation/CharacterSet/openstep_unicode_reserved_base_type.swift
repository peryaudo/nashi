// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_openstep_unicode_reserved_base_type(_ r: Recorder) {
    let reservedBase = NSOpenStepUnicodeReservedBase
    r.record("swiftType", String(reflecting: type(of: reservedBase)))
    r.record("value", Int(reservedBase))
}
