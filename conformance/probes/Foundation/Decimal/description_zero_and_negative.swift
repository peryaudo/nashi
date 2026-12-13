// SPDX-License-Identifier: Apache-2.0
// description of zero and of a negative integer (U1).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_description_zero_and_negative(_ r: Recorder) {
    r.record("zero", Decimal().description)
    r.record("minus_five", Decimal(-5).description)
}
