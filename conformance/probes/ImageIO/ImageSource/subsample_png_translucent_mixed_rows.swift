// SPDX-License-Identifier: Apache-2.0
// Linux zlib, 32 x 25 RGBA PNG with alphas 0 to 255: impulse rows, alternating rows and a mixed pattern. Row records exclude stride padding.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_subsample_png_translucent_mixed_rows(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAACAAAAAZCAYAAABQDyyRAAAFMUlEQVR42u2QaVTPWRjH75XGkmQLSdrTQiHKUlyi1B+hoUkSWULrv0VZ7yUJ2Sq0ISRbmynRwtwWVJJl/pkQWYqQPXu5d34z5/d/MS86XniRF3PP+Z7Pi+f5nOd5LiCEADFQDBYjf0wMF4PEUDE/5IP/F5CLHLQuCrVWBwu1VgcLtVYHC7V//Ta7XO7/FAv8RwS88Lui0PPdwULPdxcXeiBoq8vlPnjTywp3LnuCBRKBRCATyARygVwgEogEUoFUIBD4jwcFwh/1gSgRUWKixEUJiRIVJSAOheJQ/KM+aKvL5f5P8QNtcrncB211udz/KX6gTS6X+8B/+nSep2LN2101RpLtfdDuKe3pPaW31OByLfDbUgFyJ+dC2CEFOlyKxjHhGN+d6E30FVyIb7EtO7venAGkxe25Mo/+4yuqWduA9KyqqE9zET2TnwH4ykQweeRmGPUpGN4544F1gx2x93ArktNkRFhWb2YnVWCgQ3AOnz48k8c3nUCPspKRiXQ/DRoSS8+/jgK/ZEQCR59wGDcIw4eNK7HxyUAcuMyHnDP0JIoNC9i0o64sdvEs/kDPkRvV2aOAwzaoYIE1ba9lSafeHwr2HjAB9930oWF/TSitUcP5CT2xgosymdK3A9lTDVnt3mYGDiT0Qw0u2mhIX0O6stqMFu+1AEqzrMGvvSbC/TIJfBI9E5vNcMGh3eaTomuepPMOX+Y0NZjt67KGP64I46Zbt6IQ+yhU2DGOdipNojM3HQWJk9JBffvTcHBJAVyxoRjT8eW4I7hOZtBqkrCultVZP2aDWl7w4IImDkZQjNati0Gl1sdot5YC6lJwDRxeVQcaR32Cwz8rwbVnNfGlFeZYZYQd+e29KzmU7ceeB4Qx86GxfM2bVH4xk6KuvjLkPLiBHnzRTJ+lqoBhy3XBaiNLeOGpBCofc8ezlwTiJP0I8rQ+kQxNzmSrPEpYiXY17/KgkYMr9fVINVkRzfMwoMe07eibB0vBqKQtYMO8k7BCowL2uvsCuyUq46NzTMlrNUcy8pY/Wx8bxS7PzuI9VWV8btV7lBKjil7NtKCW3Z0puR4KynfGgx7T8qGrcg08cqUFv4zUwBYOYwnu5E7KygjrHnGIzbEt5smKdRws7GRP08pC6IeIFDDWVgYiFCG8fsEMqoW5YY8JkTgV5pH3hQ3EGquyTWNt2LVvUt73XBJfsLoSnRzdjJq+GFGrXGcaHhIOrlpkgz4fHsL5p1XgiUBr/G6YFx7zNp5sPFVKKv0+sN6musz95Qx+PA3zt17paLRxDQJfTTOozctndFuaHrjp5Q4GGCdAz2c34anj3fAXTwmeYLCJRD4uIlVHWpjGQku2RCeAZz5M558PPkXj3XXR1gHzqOxePO2/rwosdlUBGf0c4Kfb4RDFFeItzs34z94WRP2mlCzancbSnRrYxx46fNwNN755Vxy64ShDIMqpJ73Tw5Xq3kgG3rsaQY6jOWRdV0O7yhK8a5sSvi1xIjqdE4lXeR07vdmEfbML5La/FPCdFxXQrY0SpG0TQ5e3q6HZRbqghXiBSeOy4Q7WDKvP22CtNZF42RgZyfqqTprzFrKJoalsu2UT/+vjGK6ZE4aWBlUgYBgaCqSWlSD/ow5UyAmBU4Ku4D3m2rj23Qoy8PcK4u+vxfLMglm7V5e5JF2T7/YOQvdMypHB8wHU70QgzV1aBuBADeDwJADGpJTCu4v6Y31dKfZ9dImcPaROwHx/Zq95kUXX9uM1+/243twLyEddDZ2540t5fAn9GyxJNzI3kQMkAAAAAElFTkSuQmCC")!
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
