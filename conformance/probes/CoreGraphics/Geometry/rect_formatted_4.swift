// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_formatted_4(_ r: Recorder) {
    let value: CGRect = .infinite
    r.record("reflectiveText", String(reflecting: value))
}
