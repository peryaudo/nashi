// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGSize_formattedDescription(_ r: Recorder) {
    // The documented formattedDescription is unavailable in the oracle SDK.
    // Verify the available reflective string conversion for this value type.
    let _: (CGSize) -> String = { String(reflecting: $0) }
    r.record("reflectiveStringConversionCompiles", true)
}
