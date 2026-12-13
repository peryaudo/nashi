// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_conformances_NSLocale(_ r: Recorder) {
    func nscoding<T: NSCoding>(_ type: T.Type) -> Bool { true }
    func nscopying<T: NSCopying>(_ type: T.Type) -> Bool { true }
    func nssecurecoding<T: NSSecureCoding>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [nscoding(NSLocale.self), nscopying(NSLocale.self), nssecurecoding(NSLocale.self)])
}
