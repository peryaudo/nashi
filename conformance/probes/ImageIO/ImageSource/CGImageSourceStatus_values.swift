// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_CGImageSourceStatus_values(_ r: Recorder) {
    r.record("statusUnexpectedEOF", CGImageSourceStatus.statusUnexpectedEOF.rawValue)
    r.record("statusInvalidData", CGImageSourceStatus.statusInvalidData.rawValue)
    r.record("statusUnknownType", CGImageSourceStatus.statusUnknownType.rawValue)
    r.record("statusReadingHeader", CGImageSourceStatus.statusReadingHeader.rawValue)
    r.record("statusIncomplete", CGImageSourceStatus.statusIncomplete.rawValue)
    r.record("statusComplete", CGImageSourceStatus.statusComplete.rawValue)
}
