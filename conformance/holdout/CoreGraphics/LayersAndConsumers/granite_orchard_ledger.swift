// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_granite_orchard_ledger(_ r: Recorder) {
    let gray = CGContext(data: nil, width: 25, height: 19, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    let c = CGLayer(gray, size: CGSize(width: 21, height: 4), auxiliaryInfo: nil)!.context!
    r.record("dimensions", [c.width, c.height, c.bytesPerRow, c.bitsPerComponent, c.bitsPerPixel])
    r.record("layout", [Int(c.bitmapInfo.rawValue), Int(c.alphaInfo.rawValue)])
    r.record("space", [c.colorSpace.map { Int($0.model.rawValue) }, c.colorSpace?.numberOfComponents])
    withExtendedLifetime(gray) {}
}
