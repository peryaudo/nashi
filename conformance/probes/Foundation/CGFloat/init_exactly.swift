// SPDX-License-Identifier: Apache-2.0
// init?(exactly:) from integers and from Double.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_init_exactly(_ r: Recorder) {
    r.record("int", CGFloat(exactly: 7)?.bitPattern)
    r.record("2pow53", CGFloat(exactly: 9_007_199_254_740_992)?.bitPattern)
    r.record("2pow53plus1", CGFloat(exactly: 9_007_199_254_740_993)?.bitPattern)
    r.record("doubleTenth", CGFloat(exactly: Double(0.1))?.bitPattern)
    r.record("doubleNaN", CGFloat(exactly: Double.nan)?.bitPattern)
    r.record("doubleInfinity", CGFloat(exactly: Double.infinity)?.bitPattern)
    r.record("floatTenth", CGFloat(exactly: Float(0.1))?.bitPattern)
    r.record("uint8", CGFloat(exactly: UInt8(200))?.bitPattern)
}
