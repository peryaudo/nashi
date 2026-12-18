// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwappedDouble_type_description(_ r: Recorder) {
    r.record("describing", String(describing: NSSwappedDouble.self))
    r.record("reflecting", String(reflecting: NSSwappedDouble.self))
}
