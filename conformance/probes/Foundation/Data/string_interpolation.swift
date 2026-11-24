// SPDX-License-Identifier: Apache-2.0
// Interaction: a Data in a string interpolation and in String(describing:).
import Foundation
import ProbeKit

func probe_Foundation_Data_string_interpolation(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("interpolated", "\(d)")
    r.record("describing", String(describing: d))
}
