// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_cedar_dahlia(_ r: Recorder) {
    let children = Mirror(reflecting: NSSwappedDouble(v: 42)).children
    r.record("labels", children.map { $0.label ?? "nil" })
    r.record("values", children.map { String(describing: $0.value) })
}
