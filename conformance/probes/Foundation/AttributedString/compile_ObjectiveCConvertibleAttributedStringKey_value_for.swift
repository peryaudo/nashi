// SPDX-License-Identifier: Apache-2.0
// Compile probe of ObjectiveCConvertibleAttributedStringKey.value(for:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_ObjectiveCConvertibleAttributedStringKey_value_for(
    _ r: Recorder
) {
    func check<T: ObjectiveCConvertibleAttributedStringKey>(_ type: T.Type, _ value: T.ObjectiveCValue) throws
        -> T.Value
    {
        try type.value(for: value)
    }
    r.record("compiled", true)
}
