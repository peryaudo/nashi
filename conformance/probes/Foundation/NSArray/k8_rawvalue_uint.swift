// SPDX-License-Identifier: Apache-2.0
// K8: NSBinarySearchingOptions.firstEqual.rawValue bound to a UInt.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k8_rawvalue_uint(_ r: Recorder) {
    let raw: UInt = NSBinarySearchingOptions.firstEqual.rawValue
    r.record("raw", raw)
}
