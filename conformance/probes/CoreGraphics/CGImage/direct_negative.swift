// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_direct_negative(_ r: Recorder) {
    final class State {
        var log: [String] = []
        let memory = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)
        deinit { memory.deallocate() }
    }
    let state = State()
    for i in 0..<8 { state.memory.assumingMemoryBound(to: UInt8.self)[i] = UInt8(i + 10) }
    let info = Unmanaged.passUnretained(state).toOpaque()
    let pointer: CGDataProviderGetBytePointerCallback = { info in
        let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
        state.log.append("pointer")
        return UnsafeRawPointer(state.memory)
    }
    let position: CGDataProviderGetBytesAtPositionCallback = { info, buffer, offset, count in
        let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
        state.log.append("position")
        state.log.append(String(offset))
        state.log.append(String(count))
        guard offset >= 0 && offset < 8 else { return 0 }
        let n = min(count, 8 - Int(offset))
        buffer.copyMemory(from: state.memory.advanced(by: Int(offset)), byteCount: n)
        return n
    }
    var callbacks = CGDataProviderDirectCallbacks(version: 0, getBytePointer: nil, releaseBytePointer: { info, _ in
        Unmanaged<State>.fromOpaque(info!).takeUnretainedValue().log.append("releasePointer")
    }, getBytesAtPosition: position, releaseInfo: { info in
        Unmanaged<State>.fromOpaque(info!).takeUnretainedValue().log.append("releaseInfo")
    })
    autoreleasepool {
        var provider = CGDataProvider(directInfo: info, size: -1, callbacks: &callbacks)
        r.record("exists", provider != nil)
        r.record("infoMatches", provider?.info == info)
        r.record("creation", state.log)
        r.record("first", provider?.data.map { Array($0 as Data) })
        r.record("firstLog", state.log)
        r.record("second", provider?.data.map { Array($0 as Data) })
        provider = nil
        r.record("providerGone", state.log)
    }
    r.record("afterPool", state.log)
    withExtendedLifetime(state) {}
}
