// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_scope_values(_ r: Recorder) {
    let scopes: [CTFontManagerScope] = [.none, .process, .persistent, .user]
    r.record("rawValues", scopes.map { $0.rawValue })
    r.record("userEqualsPersistent", CTFontManagerScope.user == .persistent)
    r.record("hashConsistent", scopes.map { CTFontManagerScope(rawValue: $0.rawValue)?.hashValue == $0.hashValue })
    r.record("setCount", Set(scopes).count)
    for raw: UInt32 in [0, 1, 2, 3, 4, 5, UInt32.max] {
        r.record(String(raw), CTFontManagerScope(rawValue: raw)?.rawValue)
    }
}
