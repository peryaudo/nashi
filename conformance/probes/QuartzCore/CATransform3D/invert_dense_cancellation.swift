// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func bits(_ t: CATransform3D) -> [String] {
    let entries = [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24,
                   t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44]
    return entries.map {
        let value = Double($0)
        return value.isNaN ? "nan" : String(value.bitPattern, radix: 16)
    }
}

func probe_QuartzCore_CATransform3D_invert_dense_cancellation(_ r: Recorder) {
    let matrices: [[CGFloat]] = [
        // The first two rows are nearly proportional.
        [1.1234567, -2.3456781, 3.4567892, 4.5678913,
         2.2469135, -4.6913564, 6.9135786, 9.1357827,
         -0.7142857, 3.1415926, 0.3123456, -5.1234567,
         2.7182818, -0.2345678, 7.6543219, 1.1357924],
        // The second and fourth columns are nearly proportional at different scales.
        [2.125e8, 0.3123456, -7.654321e-6, -0.93703681,
         -3.75e7, -8.1234567, 2.345678e-5, 24.37037012,
         1.875e8, 2.7182818, -9.876543e-6, -8.15484535,
         -6.25e7, 5.4321987, 3.141592e-5, -16.29659614],
        // Large leading entries coexist with tiny entries; several minors cancel.
        [1.23456789e12, -1.23456788e12, 1.25e-7, 3.1415926,
         2.34567891e12, -2.34567889e12, -3.75e-8, -2.7182818,
         -3.45678912e11, 3.45678911e11, 5.125e-7, 0.1234567,
         4.56789123e11, -4.56789120e11, -8.375e-7, 7.6543219],
        // Dense decimal entries with cancellation distributed across rows and columns.
        [0.123456789, 9.87654321, -1.23456789, 7.65432109,
         0.246913579, 19.75308643, -2.46913579, 15.30864219,
         -8.7654321, 0.22222222, 3.33333333, 2.34567891,
         4.56789123, -7.77777777, 6.54321987, -0.98765432]
    ]
    func matrix(_ e: [CGFloat]) -> CATransform3D {
        CATransform3D(m11: e[0], m12: e[1], m13: e[2], m14: e[3],
                      m21: e[4], m22: e[5], m23: e[6], m24: e[7],
                      m31: e[8], m32: e[9], m33: e[10], m34: e[11],
                      m41: e[12], m42: e[13], m43: e[14], m44: e[15])
    }
    for (index, entries) in matrices.enumerated() {
        r.record("inverse_\(index)", bits(CATransform3DInvert(matrix(entries))))
        // Move the same cancellation to different cofactors and determinant terms.
        var transposed: [CGFloat] = []
        var permuted: [CGFloat] = []
        for row in 0..<4 {
            let sourceRow = (row + 1) % 4
            for column in 0..<4 {
                let sourceColumn = (column + 2) % 4
                let transposedIndex = column * 4 + row
                let permutedIndex = sourceRow * 4 + sourceColumn
                transposed.append(entries[transposedIndex])
                permuted.append(entries[permutedIndex])
            }
        }
        r.record("transposed_\(index)", bits(CATransform3DInvert(matrix(transposed))))
        r.record("permuted_\(index)", bits(CATransform3DInvert(matrix(permuted))))
    }
}
