// SPDX-License-Identifier: Apache-2.0
// S11: sortedArray(using:) on an empty array: the count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_s11_selector_empty(_ r: Recorder) {
    r.record("count", NSArray().sortedArray(using: #selector(NSNumber.compare(_:))).count)
}
