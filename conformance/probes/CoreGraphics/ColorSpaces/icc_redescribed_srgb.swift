// SPDX-License-Identifier: Apache-2.0
// CGColorSpace(iccData:) of the generated sRGB matrix profile with another description.
// The profile is built here from the published primaries, white point and transfer function
// (https://www.w3.org/TR/css-color-4/) in the ICC format.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_redescribed_srgb(_ r: Recorder) {
    func fixed(_ value: Double) -> [UInt8] {
        be(UInt32(bitPattern: Int32((value * 65536).rounded())))
    }
    func be(_ value: UInt32) -> [UInt8] {
        [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: value >> $0) }
    }
    func solve(_ m: [[Double]], _ v: [Double]) -> [Double] {
        func det(_ a: [[Double]]) -> Double {
            let first = a[0][0] * (a[1][1] * a[2][2] - a[1][2] * a[2][1])
            let second = a[0][1] * (a[1][0] * a[2][2] - a[1][2] * a[2][0])
            let third = a[0][2] * (a[1][0] * a[2][1] - a[1][1] * a[2][0])
            return first - second + third
        }
        return (0..<3).map { column in
            var replaced = m
            for row in 0..<3 { replaced[row][column] = v[row] }
            return det(replaced) / det(m)
        }
    }
    func apply(_ m: [[Double]], _ v: [Double]) -> [Double] {
        (0..<3).map { m[$0][0] * v[0] + m[$0][1] * v[1] + m[$0][2] * v[2] }
    }
    // D50 colorants of primaries given as xy chromaticities with white D65, Bradford adapted.
    func colorants(_ primaries: [(Double, Double)]) -> [[Double]] {
        let columns = primaries.map { [$0.0 / $0.1, 1, (1 - $0.0 - $0.1) / $0.1] }
        let matrix = (0..<3).map { row in columns.map { $0[row] } }
        let white = [0.3127 / 0.3290, 1, (1 - 0.3127 - 0.3290) / 0.3290]
        let d50 = [0.9642, 1, 0.8249]
        let scale = solve(matrix, white)
        let bradford = [[0.8951, 0.2664, -0.1614], [-0.7502, 1.7135, 0.0367], [0.0389, -0.0685, 1.0296]]
        let source = apply(bradford, white), target = apply(bradford, d50)
        return (0..<3).map { column in
            let cone = apply(bradford, (0..<3).map { matrix[$0][column] * scale[column] })
            return solve(bradford, (0..<3).map { cone[$0] * target[$0] / source[$0] })
        }
    }
    // An ICC version 2.1 RGB display profile: one 1024-entry curve with the sRGB transfer
    // function shared by the three channels.
    func profile(_ description: String, _ primaries: [(Double, Double)]) -> Data {
        func xyz(_ v: [Double]) -> [UInt8] { Array("XYZ ".utf8) + be(0) + v.flatMap { fixed($0) } }
        let text = Array(description.utf8) + [0]
        let desc = Array("desc".utf8) + be(0) + be(UInt32(text.count)) + text + [UInt8](repeating: 0, count: 78)
        let cprt = Array("text".utf8) + be(0) + Array("No copyright".utf8) + [0]
        var curve = Array("curv".utf8) + be(0) + be(1024)
        for i in 0..<1024 {
            let v = Double(i) / 1023
            let linear = v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            let entry = UInt16((linear * 65535).rounded())
            curve += [UInt8(entry >> 8), UInt8(entry & 255)]
        }
        let c = colorants(primaries)
        let blocks = [desc, cprt, xyz([0.9642, 1, 0.8249]), xyz(c[0]), xyz(c[1]), xyz(c[2]), curve]
        let tags = [("desc", 0), ("cprt", 1), ("wtpt", 2), ("rXYZ", 3), ("gXYZ", 4), ("bXYZ", 5),
                    ("rTRC", 6), ("gTRC", 6), ("bTRC", 6)]
        let start = 128 + 4 + 12 * tags.count
        var body: [UInt8] = []
        var places: [(Int, Int)] = []
        for block in blocks {
            places.append((start + body.count, block.count))
            body += block + [UInt8](repeating: 0, count: (4 - block.count % 4) % 4)
        }
        var table = be(UInt32(tags.count))
        for (signature, block) in tags {
            table += Array(signature.utf8) + be(UInt32(places[block].0)) + be(UInt32(places[block].1))
        }
        var header = be(UInt32(128 + table.count + body.count)) + be(0) + be(0x02100000)
        header += Array("mntrRGB XYZ ".utf8)
        header += [7, 208, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0]
        header += Array("acsp".utf8) + [UInt8](repeating: 0, count: 28)
        header += [0.9642, 1, 0.8249].flatMap { fixed($0) }
        header += [UInt8](repeating: 0, count: 128 - header.count)
        return Data(header + table + body)
    }
    let data = profile("Nashi generated sample", [(0.64, 0.33), (0.30, 0.60), (0.15, 0.06)])
    guard let space = CGColorSpace(iccData: data as CFData),
          let named = CGColorSpace(name: CGColorSpace.sRGB) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    r.record("name", space.name.map { $0 as String })
    r.record("model", Int(space.model.rawValue))
    r.record("equalsNamed", space == named)
    r.record("isWideGamutRGB", space.isWideGamutRGB)
    r.record("supportsOutput", space.supportsOutput)
}
