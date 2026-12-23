// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_type_identity(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    let c = bitmap(16, 16)
    let size = CGSize(width: 4, height: 4)
    let layer = CGLayer(c, size: size, auxiliaryInfo: nil)!
    let twin = CGLayer(c, size: size, auxiliaryInfo: nil)!
    let data = NSMutableData()
    let consumer = CGDataConsumer(data: data as CFMutableData)!
    let other = CGDataConsumer(data: data as CFMutableData)!
    r.record("layerID", CGLayer.typeID == CFGetTypeID(layer))
    r.record("consumerID", CGDataConsumer.typeID == CFGetTypeID(consumer))
    r.record("distinct", CGLayer.typeID != CGDataConsumer.typeID)
    r.record("layerSelf", layer == layer)
    r.record("layerTwin", layer == twin)
    r.record("consumerSelf", consumer == consumer)
    r.record("consumerTwin", consumer == other)
    r.record("layerHash", layer.hashValue == layer.hashValue)
    r.record("layers", Set([layer, twin, layer]).count)
    r.record("consumers", Set([consumer, other, consumer]).count)
    withExtendedLifetime(c) {}
}
