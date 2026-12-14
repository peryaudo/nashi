// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_properties_nil_selector_other(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "rank", ascending: false, selector: nil)
    r.record("key", descriptor.key)
    r.record("ascending", descriptor.ascending)
    r.record("selector", descriptor.selector.map(NSStringFromSelector))
    r.record("has_key_path", descriptor.keyPath != nil)
}
