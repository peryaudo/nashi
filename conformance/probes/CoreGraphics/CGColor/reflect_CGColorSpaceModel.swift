// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_reflect_CGColorSpaceModel(_ r: Recorder) {
    r.record("name", String(reflecting: CGColorSpaceModel.self))
}
