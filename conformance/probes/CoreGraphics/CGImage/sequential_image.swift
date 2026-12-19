// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_sequential_image(_ r: Recorder) {
    final class State {
        var log: [String] = []
        var offset = 0
    }
    let state = State()
    let info = Unmanaged.passUnretained(state).toOpaque()
    let get: CGDataProviderGetBytesCallback = { info, buffer, count in
        let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
        state.log.append("get")
        state.log.append(String(count))
        let n = min(count, 8 - state.offset)
        for i in 0..<n { buffer.assumingMemoryBound(to: UInt8.self)[i] = UInt8(state.offset + i + 10) }
        state.offset += n
        return n
    }
    var callbacks = CGDataProviderSequentialCallbacks(version: 0, getBytes: get, skipForward: { info, count in
        let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
        state.log.append("skip")
        let n = min(count, off_t(8 - state.offset))
        state.offset += Int(n)
        return n
    }, rewind: { info in
        let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
        state.log.append("rewind")
        state.offset = 0
    }, releaseInfo: { info in
        Unmanaged<State>.fromOpaque(info!).takeUnretainedValue().log.append("release")
    })
    autoreleasepool {
        var provider = CGDataProvider(sequentialInfo: info, callbacks: &callbacks)
        r.record("exists", provider != nil)
        r.record("infoMatches", provider?.info == info)
        r.record("creation", state.log)
        var image: CGImage? = provider.flatMap { CGImage(width: 2, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 8, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: $0, decode: nil, shouldInterpolate: false, intent: .defaultIntent) }
        r.record("imageExists", image != nil)
        r.record("imageCreation", state.log)
        r.record("imageBytes", image?.dataProvider?.data.map { Array($0 as Data) })
        provider = nil
        r.record("providerGone", state.log)
        image = nil
        r.record("imageGone", state.log)
    }
    r.record("afterPool", state.log)
    withExtendedLifetime(state) {}
}
