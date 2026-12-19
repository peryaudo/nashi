// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_callback_info_given(_ r: Recorder) {
    let pointer = UnsafeMutablePointer<Bool>.allocate(capacity: 1)
    pointer.initialize(to: false)
    defer { pointer.deinitialize(count: 1); pointer.deallocate() }
    var callbacks = CGPatternCallbacks(version: 0, drawPattern: { info, c in
        info?.assumingMemoryBound(to: Bool.self).pointee = true
        c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
    }, releaseInfo: nil)
    let pattern = CGPattern(info: UnsafeMutableRawPointer(pointer), bounds: CGRect(x: 0, y: 0, width: 16, height: 16), matrix: .identity, xStep: 16, yStep: 16, tiling: .constantSpacing, isColored: true, callbacks: &callbacks)!
    let context = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setFillColorSpace(CGColorSpace(patternBaseSpace: nil)!)
    context.setFillPattern(pattern, colorComponents: [1])
    context.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
    r.record("calledWithInfo", pointer.pointee)
}
