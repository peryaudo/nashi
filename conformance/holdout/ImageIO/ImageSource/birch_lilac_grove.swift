// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 54 x 42.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_birch_lilac_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQECAgMCAgICAgQDAwIDBQQFBQUEBAQFBgcGBQUHBgQEBgkGBwgICAgIBQYJCgkICgcICAj/2wBDAQEBAQICAgQCAgQIBQQFCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAj/wAARCAAqADYDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD816/Hz/qoCgAoA+ufgH/yJ+pf9hOT/wBFRV8ln38Zen6s/wCRv9vh/wAnhy3/ALFlH/1Kxh7fXiH+IYUAFAH5r1+kH/pQBQAUAfXPwD/5E/Uv+wnJ/wCioq+Sz7+MvT9Wf8jf7fD/AJPDlv8A2LKP/qVjD2+vEP8AEMKACgD8tv8AhJbH/nld/wDfK/41/qz/AMUzuO/+gvCf+DK3/wAzn/ZZ/wAVn/C7/oAzD/wVh/8A5qD/AISWx/55Xf8A3yv+NH/FM7jv/oLwn/gyt/8AM4f8Vn/C7/oAzD/wVh//AJqD/hJbH/nld/8AfK/40f8AFM7jv/oLwn/gyt/8zh/xWf8AC7/oAzD/AMFYf/5qP0i/Y9+F+v8AxP8Ahnrmv6BeaPaWcOuzWbLeSOjl1t7dyQERhjEi9/Xiv8vPpsVV4L8VYfhfij99iK2HhiE8P78FCdSrTSbqeylzc1KTaUWrOPvNtpf5jfTR4Bxn0oOKcPx9wDKOGweGw8MHKOMbp1XVp1KtaUoxoxxEHTcMRBJualzKScUknL6u/wCGaPHf/QW8Jf8Af+b/AONV/H3/ABN/w1/z4r/+A0//AJafyJ/xSj8RP+g3Bf8Agyv/APMwf8M0eO/+gt4S/wC/83/xqj/ib/hr/nxX/wDAaf8A8tD/AIpR+In/AEG4L/wZX/8AmYP+GaPHf/QW8Jf9/wCb/wCNUf8AE3/DX/Piv/4DT/8Alof8Uo/ET/oNwX/gyv8A/Mx/PxX/AHln4OFABQB+6P8AwTH/AOSC+Lf+xvuv/SKzr/ju/wBIO/5PPln/AGK6P/qXjT/ZD9nn/wAkXiv+wqf/AKaoH6L1/hQf3gFABQB/IvX/AKdB/wAv4UAFAH7o/wDBMf8A5IL4t/7G+6/9IrOv+O7/AEg7/k8+Wf8AYro/+peNP9kP2ef/ACReK/7Cp/8ApqgfovX+FB/eAUAFAH8i9f8Ap0H/AC/hQAUAfuj/AMEx/wDkgvi3/sb7r/0is6/47v8ASDv+Tz5Z/wBiuj/6l40/2Q/Z5/8AJF4r/sKn/wCmqB+i9f4UH94BQAUAf//Z")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    func observe(_ image: CGImage?, _ label: String) {
        guard let image else { r.record(label, nil); return }
        let w = image.width
        let h = image.height
        r.record(label + "_layout", [w, h, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
        r.record(label + "_space", image.colorSpace.flatMap { $0.name }.map { String(describing: $0) })
        r.record(label + "_model", image.colorSpace?.model.rawValue)
        let points = [(w/4, h/4), (3*w/4, h/4), (w/4, 3*h/4), (3*w/4, 3*h/4)]
        if let bytes = image.dataProvider?.data {
            let length = CFDataGetLength(bytes)
            if let base = CFDataGetBytePtr(bytes) {
                var samples: [[UInt8]] = []
                for (x, y) in points {
                    let first = y * image.bytesPerRow + x * image.bitsPerPixel / 8
                    let count = max(1, (image.bitsPerPixel + 7) / 8)
                    if first >= 0 && first + count <= length {
                        samples.append(Array(UnsafeBufferPointer(start: base + first, count: count)))
                    }
                }
                r.record(label + "_provider", samples)
            }
        }
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let memory = context.data else { return }
        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        let bytes = memory.assumingMemoryBound(to: UInt8.self)
        r.record(label + "_drawn", points.map { x, y in
            (0..<4).map { Double(bytes[y*w*4+x*4+$0])/255 }
        }, as: .sample)
    }
    observe(CGImageSourceCreateImageAtIndex(source, 0, nil), "image")
}
