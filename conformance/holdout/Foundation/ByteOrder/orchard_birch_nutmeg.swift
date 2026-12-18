// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_birch_nutmeg(_ r: Recorder) {
    let children = Mirror(reflecting: NSSwappedFloat(v: 42)).children
    r.record("labels", children.map { $0.label ?? "nil" })
    r.record("values", children.map { String(describing: $0.value) })
}
