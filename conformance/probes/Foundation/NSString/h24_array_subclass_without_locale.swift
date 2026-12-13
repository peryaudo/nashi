// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ThreeDescriptions: NSArray {
    override var count: Int { 0 }
    override func object(at index: Int) -> Any { "" }
    override var description: String { "plain" }
    override func description(withLocale locale: Any?) -> String {
        locale == nil ? "nilLocale" : "withLocale"
    }
    override func description(withLocale locale: Any?, indent level: Int) -> String {
        locale == nil ? "indentNilLocale" : "indentWithLocale"
    }
}

func probe_Foundation_NSString_h24_array_subclass_without_locale(_ r: Recorder) {
    r.record("format", String(format: "%@", ThreeDescriptions()))
    r.record("nilLocale", String(format: "%@", locale: nil, ThreeDescriptions()))
}
