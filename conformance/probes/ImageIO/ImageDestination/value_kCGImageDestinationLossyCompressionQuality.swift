// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_value_kCGImageDestinationLossyCompressionQuality(_ r: Recorder) {
    r.record("value", String(describing: kCGImageDestinationLossyCompressionQuality))
}
