// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_memory_image_true(_ r: Recorder) {
    final class State {
        var releases = 0
        let memory = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)
        deinit { memory.deallocate() }
    }
    let state = State()
    let bytes = state.memory.assumingMemoryBound(to: UInt8.self)
    for i in 0..<8 { bytes[i] = UInt8(i + 1) }
    let info = Unmanaged.passUnretained(state).toOpaque()
    var image: CGImage?
    var earlier: Data?
    autoreleasepool {
        let provider = CGDataProvider(dataInfo: info, data: state.memory, size: 8, releaseData: { info, _, _ in
            Unmanaged<State>.fromOpaque(info!).takeUnretainedValue().releases += 1
        })!
        image = CGImage(width: 2, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 8, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
        earlier = image?.dataProvider?.data.map { $0 as Data }
    }
    r.record("withImage", state.releases)
    bytes[0] = 91
    autoreleasepool {
        r.record("afterMutation", image?.dataProvider?.data.map { Array($0 as Data) })
        image = nil
    }
    r.record("afterImage", state.releases)
    r.record("earlier", earlier.map { Array($0) })
    earlier = nil
    r.record("afterEarlier", state.releases)
    withExtendedLifetime(state) {}
}
