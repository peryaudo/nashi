// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_formatted_0(_ r: Recorder) {
    let value = CGSize(width: 2, height: -3)
    r.record("reflectiveText", String(reflecting: value))
}
