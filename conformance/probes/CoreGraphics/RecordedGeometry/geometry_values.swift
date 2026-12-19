// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_RecordedGeometry_geometry_values(_ r: Recorder) {
    let point = CGPoint(x: 1.25, y: -2.5)
    let size = CGSize(width: 3.5, height: 4.25)
    let rect = CGRect(x: -1, y: 2, width: 3, height: 4)

    r.record("point", point)
    r.record("size", size)
    r.record("rect", rect)

    r.record("pointArray", [point])
    r.record("sizeArray", [size])
    r.record("rectArray", [rect])

    r.record("pointDictionary", ["value": point])
    r.record("sizeDictionary", ["value": size])
    r.record("rectDictionary", ["value": rect])

    let optionalPoint: CGPoint? = point
    let optionalSize: CGSize? = size
    let optionalRect: CGRect? = rect
    let nilPoint: CGPoint? = nil
    let nilSize: CGSize? = nil
    let nilRect: CGRect? = nil

    r.record("optionalPoint", optionalPoint)
    r.record("optionalSize", optionalSize)
    r.record("optionalRect", optionalRect)
    r.record("nilPoint", nilPoint)
    r.record("nilSize", nilSize)
    r.record("nilRect", nilRect)

    r.record("optionalPointArray", [optionalPoint, nilPoint])
    r.record("optionalSizeArray", [optionalSize, nilSize])
    r.record("optionalRectArray", [optionalRect, nilRect])
    r.record("optionalPointDictionary", ["some": optionalPoint, "none": nilPoint])
    r.record("optionalSizeDictionary", ["some": optionalSize, "none": nilSize])
    r.record("optionalRectDictionary", ["some": optionalRect, "none": nilRect])
}
