// SPDX-License-Identifier: Apache-2.0
// NSDecimalMaxSize against the digits a Decimal carries.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalmaxsize_covers_words(_ r: Recorder) {
    r.record("bits_at_least_128", Int(NSDecimalMaxSize) * 16 >= 128)
    r.record("greatest", Decimal.greatestFiniteMagnitude.description)
}
