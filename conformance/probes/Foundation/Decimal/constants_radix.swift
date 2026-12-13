// SPDX-License-Identifier: Apache-2.0
// radix.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_constants_radix(_ r: Recorder) {
    r.record("radix", Decimal.radix)
}
