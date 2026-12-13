// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_bridge_object_type_name(_ r: Recorder) {
    let v = DateComponents(year: 2024)
    r.record("type", String(describing: type(of: v as AnyObject)))
    let n = NSDateComponents()
    r.record("castBack", (n as Any) is DateComponents)
}
