// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_reversed_domain_drawing(_ r: Recorder) {
    final class State {
        let lock = NSLock()
        var called = false
        var minimum: CGFloat = .infinity
        var maximum: CGFloat = -.infinity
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
        state.lock.unlock()
        output[0] = input[0]
        output[1] = input[0]
        output[2] = 0.25
        output[3] = 1
    }, releaseInfo: nil)
    let candidate = CGFunction(info: info, domainDimension: 1, domain: [1, 0], rangeDimension: 4, range: [0, 1, 0, 1, 0, 1, 0, 1], callbacks: &callbacks)
    r.record("functionCreated", candidate != nil)
    guard let function = candidate else { return }
    let shadingCandidate = CGShading(axialSpace: CGColorSpaceCreateDeviceRGB(), start: CGPoint(x: 16, y: 32), end: CGPoint(x: 48, y: 32), function: function, extendStart: true, extendEnd: true)
    r.record("shadingCreated", shadingCandidate != nil)
    guard let shading = shadingCandidate else { return }
    let size = 64
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.drawShading(shading)
        let points = [(4, 32), (12, 32), (20, 32), (27, 32), (39, 32), (39, 12), (44, 32), (56, 32)]
        let samples = points.map { x, y in
            let offset = ((size - 1 - y) * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
    }
    state.lock.lock()
    r.record("called", state.called)
    if state.called {
        r.record("minimum", Double(state.minimum))
        r.record("maximum", Double(state.maximum))
    }
    state.lock.unlock()
}
