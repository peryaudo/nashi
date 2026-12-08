// SPDX-License-Identifier: Apache-2.0
// The exponent and significand widths.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_type_bit_counts(_ r: Recorder) {
    r.record("exponentBitCount", CGFloat.exponentBitCount)
    r.record("significandBitCount", CGFloat.significandBitCount)
}
