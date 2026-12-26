// SPDX-License-Identifier: Apache-2.0
// Linux zlib, 33 x 24 RGB PNG: impulse rows, alternating rows and a mixed pattern. Row records exclude stride padding.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_subsample_png_divisible_height_rows(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAACEAAAAYCAIAAAD78wNdAAADg0lEQVR42mNooD1gGF52/MdmF7UEGYZjfDD8P4BTHQVSdPHHBxEbrhPPaEoy0NoCIDnqj1F/0MQfBQEBO/ltmc5pefeKT/Fhucv9Ue3UvfzO0zs8djCyL/U6Nmlya/0dlxxV5si8Q27bG40ZHBQ8//NO2vfrdu1zFZsrub8Pbtu17n/lbA+LjonfS29tS1Iu9c8xsdn6WfPfJjH3QuYJBh8Y2Eu3Bpisn/l55aNNi7UL55YYTN/7fiLbum7/3NYZOvUPX1dqrSouzszdo5HO+jzRb1n09NTQByr+mo89ixY57060ZVEw971vOG2e9v1YVQ0Z+cLbkrtmCTNH8vpIsE+9znhv2m/10K8M82ZJPY9UNJDQqLyuf2iaGXeobYiIy9zL3s8mBekHRlYIJBw8n87VlxfsWzqHp+bp6Wa9rq5yz4kHOGZwHp8f1LZstuvaJyxbdA/vLms6tN/xJAfDhcD912fV3Xts+1Tnz5vS3Z/3Vf1iMN1fX1c3+bjtcoE/uyN3n19U9fi15XeTH9y12+WPlRnzm7pHfIleuDn/VVGzseH0mg+rj67fz5d3OVz3+YI3v1+u5jfKUq7WND/ywpt3eXxYWvF81fYXT2YbLl5flXT4sOJ1ngevQ+f/Zzjz5InoYta4JLXliu4fHmRYzu9silt1Wva0yJ03sbN5l0XpvZf0t7hR0Dh94qmwTcKil2OufFk6WfRdkJm5YHjDhYqT/TOF/HZF895ecubP225ZMy+7es74EycaBNsXRrkdWsz6+M0RFoZkTs81J8q/ti+1c7vczsp44Yi+ZHNsklP3asadXw48t60XbbNzPv+3UGLP/MTqs6usfn/+qWmzI7y1vPWc2Wbxrw8TtvCvLLb9ZJRt/XFmy4bjZ/O/iukpx78NXLGm/mP2Wiut280vORl+6a1zfvuyZ43K1ex4Oa1Z6S+vblgh8DPd20mtrfvpwStL/sgmm6cpFa1/uPbHgheO8cpdcnGX786UmXMlNZp/nZTX95utDjMOdIb/viRmJn21MGXKmrXBz78JKdlfjO2YMOOi/2UpPj6GicHCt4SilS8uzpnwequ/8T++avezhyf0cN/0Dlbimp198vGWDu2/7sVubLv7jzLfaPFWdJ6cxXR780HlPw3Zrvab+/79vr7XWaGmO9P68qZf0r93JrtUrO41/3ztm7X81uaMktMbjYUBtJed8AJEZdcAAAAASUVORK5CYII=")!
    for factor in [2, 4, 8] {
        let label = "factor_\(factor)"
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, [kCGImageSourceSubsampleFactor: factor] as CFDictionary) else {
            r.record(label, nil)
            continue
        }
        r.record(label + "_layout", [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
        r.record(label + "_model", image.colorSpace?.model.rawValue)
        guard let data = image.dataProvider?.data else { r.record(label + "_rows", nil); continue }
        let bytes = Array(data as Data)
        let rowLength = (image.width * image.bitsPerPixel + 7) / 8
        guard rowLength <= image.bytesPerRow, bytes.count >= image.bytesPerRow * (image.height - 1) + rowLength else {
            r.record(label + "_rows", nil)
            continue
        }
        r.record(label + "_rows", (0..<image.height).map { y in
            let start = y * image.bytesPerRow
            return Array(bytes[start..<(start + rowLength)])
        })
    }
}
