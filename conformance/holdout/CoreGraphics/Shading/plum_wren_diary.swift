// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_plum_wren_diary(_ r: Recorder) {
    final class State {
        let lock = NSLock()
        var minimum: CGFloat = .infinity
        var maximum: CGFloat = -.infinity
        var called = false
        var sameThread = true
        var color: CGFloat = 0.2
        let origin = Thread.current
    }
    let state = State()
    let info = Unmanaged.passUnretained(state).toOpaque()
    defer { withExtendedLifetime(state) {} }
    var callbacks = CGFunctionCallbacks(version: 0, evaluate: { info, input, output in
        let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
        state.lock.lock()
        state.called = true
        state.minimum = min(state.minimum, input[0])
        state.maximum = max(state.maximum, input[0])
        state.sameThread = state.sameThread && Thread.current === state.origin
        output[0] = state.color
        output[1] = input[0]
        output[2] = 0
        output[3] = 1
        state.lock.unlock()
    }, releaseInfo: nil)
    guard let function = CGFunction(info: info, domainDimension: 1, domain: [0, 1], rangeDimension: 4, range: nil, callbacks: &callbacks) else { r.record("functionCreated", false); return }
    func stage(_ key: String) {
        state.lock.lock()
        r.record(key, state.called)
        state.called = false
        state.lock.unlock()
    }
    stage("functionCreation")
    guard let shading = CGShading(axialSpace: CGColorSpaceCreateDeviceRGB(), start: CGPoint(x: 12, y: 32), end: CGPoint(x: 48, y: 32), function: function, extendStart: false, extendEnd: false) else { r.record("shadingCreated", false); return }
    stage("shadingCreation")
    let context = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.drawShading(shading)
    stage("firstDrawing")
    let secondContext = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    secondContext.drawShading(shading)
    stage("secondDrawing")
}
