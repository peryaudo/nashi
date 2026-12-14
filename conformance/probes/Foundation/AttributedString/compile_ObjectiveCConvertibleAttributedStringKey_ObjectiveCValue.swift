// SPDX-License-Identifier: Apache-2.0
// Compile probe of ObjectiveCConvertibleAttributedStringKey.ObjectiveCValue.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_ObjectiveCConvertibleAttributedStringKey_ObjectiveCValue(
    _ r: Recorder
) {
    func check<T: ObjectiveCConvertibleAttributedStringKey>(_ type: T.Type, _ value: T.ObjectiveCValue)
        -> NSObject
    {
        value
    }
    r.record("compiled", true)
}
