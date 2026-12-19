// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_release_direct(_ r: Recorder) {
    let count = UnsafeMutablePointer<Int>.allocate(capacity: 1)
    count.initialize(to: 0)
    defer { count.deinitialize(count: 1); count.deallocate() }
    autoreleasepool {
        var callbacks = CGPatternCallbacks(version: 0, drawPattern: { _, _ in }, releaseInfo: { info in
            info?.assumingMemoryBound(to: Int.self).pointee += 1
        })
        
        autoreleasepool {
            let pattern = CGPattern(info: UnsafeMutableRawPointer(count), bounds: CGRect(x: 0, y: 0, width: 16, height: 16), matrix: .identity, xStep: 16, yStep: 16, tiling: .constantSpacing, isColored: true, callbacks: &callbacks)!
            withExtendedLifetime(pattern) {}
        }
        r.record("afterCallerScope", count.pointee)
        
    }
    r.record("afterPool", count.pointee)
}
