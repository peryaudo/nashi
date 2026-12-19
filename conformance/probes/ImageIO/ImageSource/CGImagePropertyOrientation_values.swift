// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_CGImagePropertyOrientation_values(_ r: Recorder) {
    r.record("up", CGImagePropertyOrientation.up.rawValue)
    r.record("upMirrored", CGImagePropertyOrientation.upMirrored.rawValue)
    r.record("down", CGImagePropertyOrientation.down.rawValue)
    r.record("downMirrored", CGImagePropertyOrientation.downMirrored.rawValue)
    r.record("leftMirrored", CGImagePropertyOrientation.leftMirrored.rawValue)
    r.record("right", CGImagePropertyOrientation.right.rawValue)
    r.record("rightMirrored", CGImagePropertyOrientation.rightMirrored.rawValue)
    r.record("left", CGImagePropertyOrientation.left.rawValue)
}
