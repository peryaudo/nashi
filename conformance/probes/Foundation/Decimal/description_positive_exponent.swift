// SPDX-License-Identifier: Apache-2.0
// description of values built with a positive exponent (U1).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_description_positive_exponent(_ r: Recorder) {
    r.record("e3", Decimal(sign: .plus, exponent: 3, significand: 1).description)
    r.record("e40", Decimal(sign: .plus, exponent: 40, significand: 7).description)
}
