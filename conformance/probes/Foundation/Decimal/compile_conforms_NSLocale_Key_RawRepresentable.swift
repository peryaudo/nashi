// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSLocale.Key: RawRepresentable.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_conforms_NSLocale_Key_RawRepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_ type: T.Type) {}
    require(NSLocale.Key.self)
    r.record("compiled", true)
}
