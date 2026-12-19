// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_direct_nil_info(_ r: Recorder) {
    var callbacks = CGDataProviderDirectCallbacks(version: 0, getBytePointer: nil, releaseBytePointer: nil, getBytesAtPosition: { _, buffer, offset, count in
        guard offset >= 0 && offset < 4 else { return 0 }
        let n = min(count, 4 - Int(offset))
        for i in 0..<n { buffer.assumingMemoryBound(to: UInt8.self)[i] = UInt8(Int(offset) + i + 9) }
        return n
    }, releaseInfo: nil)
    let provider = CGDataProvider(directInfo: nil, size: 4, callbacks: &callbacks)
    r.record("exists", provider != nil)
    r.record("infoNil", provider?.info == nil)
    r.record("bytes", provider?.data.map { Array($0 as Data) })
}
