// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_translate_fused_products(_ r: Recorder) {
    func matrix(_ entries: [CGFloat]) -> CATransform3D { CATransform3D(m11: entries[0], m12: entries[1], m13: entries[2], m14: entries[3], m21: entries[4], m22: entries[5], m23: entries[6], m24: entries[7], m31: entries[8], m32: entries[9], m33: entries[10], m34: entries[11], m41: entries[12], m42: entries[13], m43: entries[14], m44: entries[15]) }
    let e: CGFloat = 1 + 0x1p-27
    let f: CGFloat = 1 + 0x1p-26
    for k in 0..<3 {
        for l in 0..<4 where k != l {
            var entries = [CGFloat](repeating: 0, count: 16)
            var factors = [CGFloat](repeating: 0, count: 3)
            factors[k] = e
            if l < 3 { factors[l] = 1 }
            for col in 0..<4 {
                entries[k * 4 + col] = e
                entries[l * 4 + col] = -f
            }
            let t = CATransform3DTranslate(matrix(entries), factors[0], factors[1], factors[2])
            r.record("pair_\(k)_\(l)", bits(t))
        }
    }
}
