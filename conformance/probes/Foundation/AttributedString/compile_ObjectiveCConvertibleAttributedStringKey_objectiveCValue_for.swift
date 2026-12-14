// SPDX-License-Identifier: Apache-2.0
// Compile probe of ObjectiveCConvertibleAttributedStringKey.objectiveCValue(for:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_ObjectiveCConvertibleAttributedStringKey_objectiveCValue_for(
    _ r: Recorder
) {
    func check<T: ObjectiveCConvertibleAttributedStringKey>(_ type: T.Type, _ value: T.Value) throws
        -> T.ObjectiveCValue
    {
        try type.objectiveCValue(for: value)
    }
    r.record("compiled", true)
}
