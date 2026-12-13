// SPDX-License-Identifier: Apache-2.0
// The values of NSDecimalMaxSize and NSDecimalNoScale (U5).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimal_constants(_ r: Recorder) {
    r.record("NSDecimalMaxSize", Int(NSDecimalMaxSize))
    r.record("NSDecimalNoScale", Int(NSDecimalNoScale))
}
