// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_copper_willow_postbox(_ r: Recorder) {
    for raw in [-101, 99, 102, 103, 106, 110, 200, 201, 204, 205, 300, 304, 305, 306, 307, 500, 65536] {
        r.record(String(raw), CTFontManagerError(rawValue: raw)?.rawValue)
    }
}
