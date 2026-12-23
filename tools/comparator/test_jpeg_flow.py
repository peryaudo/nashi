# SPDX-License-Identifier: Apache-2.0
"""Which records hold pixels of a decoded JPEG, by what the source of a probe does: each form, and
for each that a difference of 3 steps, a wrong color, a picture shifted by one pixel and a field of
another kind still fail (tools/comparator/README.md, "Pixels of a JPEG")."""
import unittest
import unittest.mock

import compare
import jpeg_flow
import judge
from test_compare import doc, rec
from test_conform import HOLDOUT, PUBLIC, Case

PROBE = b"""import UIKit
import ImageIO
import ProbeKit
@MainActor
func probe_A_B_c(_ r: Recorder) {
    func bitmap() -> CGImage {
        let bytes: [UInt8] = [210, 60, 20, 255]
        let provider = CGDataProvider(data: Data(bytes) as CFData)!
        return CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 4, space: s, bitmapInfo: i, provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    }
    func drawn(_ image: CGImage) -> [[Double]] {
        guard let c = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0, space: s, bitmapInfo: i), let data = c.data else { return [] }
        c.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        return [(0, 0), (1, 1)].map { x, y in (0..<4).map { Double(bytes[y*c.bytesPerRow+x*4+$0])/255 } }
    }
    func written(_ image: CGImage, _ type: CFString) -> Data {
        let data = NSMutableData()
        let destination = CGImageDestinationCreateWithData(data as CFMutableData, type, 1, nil)!
        CGImageDestinationAddImage(destination, image, nil)
        CGImageDestinationFinalize(destination)
        return data as Data
    }
    func observe(_ data: Data, prefix: String = "") {
        let source = CGImageSourceCreateWithData(data as CFData, nil)!
        for i in 0..<CGImageSourceGetCount(source) {
            let label = "frame_\\(i)"
            let decoded = CGImageSourceCreateImageAtIndex(source, i, nil)!
            r.record(prefix + label + "_size", [decoded.width, decoded.height, decoded.bytesPerRow])
            r.record(prefix + label + "_alpha", decoded.alphaInfo.rawValue)
            r.record(prefix + label + "_space", decoded.colorSpace?.name as String?)
            r.record(prefix + label + "_properties", CGImageSourceCopyPropertiesAtIndex(source, i, nil) as Any)
            if let bytes = decoded.dataProvider?.data { r.record(prefix + label + "_provider", Array(bytes as Data)) }
            r.record(prefix + label + "_drawn", drawn(decoded), as: .sample)
        }
    }
%s
}
"""

# The forms: what the body does, the keys of decoded pixels and keys that stay exact.
FORMS = {
    "a destination writes a JPEG": (
        b"""observe(written(bitmap(), "public.jpeg" as CFString))""",
        ("frame_0_provider", "frame_0_drawn", "frame_1_drawn"),
        ("frame_0_size", "frame_0_alpha", "frame_0_space", "frame_0_properties")),
    "a JPEG taken over from another source": (
        b"""let input = written(bitmap(), "public.jpeg" as CFString)
        let output = NSMutableData()
        let destination = CGImageDestinationCreateWithData(output as CFMutableData, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImageFromSource(destination, CGImageSourceCreateWithData(input as CFData, nil)!, 0, nil)
        observe(output as Data)""",
        ("frame_0_provider", "frame_0_drawn"), ("frame_0_size",)),
    "a PNG written as a JPEG, beside the PNG": (
        b"""let input = written(bitmap(), "public.png" as CFString)
        observe(input, prefix: "input_")
        observe(written(CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithData(input as CFData, nil)!, 0, nil)!, "public.jpeg" as CFString))""",
        ("frame_0_drawn", "frame_0_provider"), ("input_frame_0_drawn", "input_frame_0_provider", "frame_0_size")),
    "jpegData and sample points of a canvas": (
        b"""func canvas(_ draw: (CGContext) -> Void) -> UIImage {
            UIGraphicsImageRenderer(size: CGSize(width: 9, height: 9)).image { draw($0.cgContext) }
        }
        let image = UIImage(cgImage: bitmap())
        let copy = UIImage(data: image.jpegData(compressionQuality: 1)!)!
        r.record("quadrants", drawn(canvas { _ in copy.draw(in: CGRect(x: 0, y: 0, width: 4, height: 4)) }.cgImage!))
        r.record("original", drawn(image.cgImage!))
        r.record("orientation", copy.imageOrientation.rawValue)""",
        ("quadrants",), ("original", "orientation")),
    "a renderer's jpegData": (
        b"""let data = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).jpegData(withCompressionQuality: 1) { c in c.fill(CGRect(x: 0, y: 0, width: 4, height: 4)) }
        for q in [1.0] { r.record("pixels_\\(q)", drawn(UIImage(data: data)!.cgImage!), as: .sample) }
        r.record("header", Array(data.prefix(20)))""",
        ("pixels_1.0",), ("header",)),
    "a list of bytes written to a file and loaded": (
        b"""try? Data([255, 216, 255, 224] as [UInt8]).write(to: url)
        if let image = UIImage(contentsOfFile: url.path) { r.record("n.jpg samples", drawn(image.cgImage!)); r.record("n.jpg", [image.size.width, image.scale]) }""",
        ("n.jpg samples",), ("n.jpg",)),
    "a literal under keys of its own": (
        b"""let source = CGImageSourceCreateWithData(Data(base64Encoded: "/9j/4AAQ")! as CFData, nil)!
        let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
        guard let data = image.dataProvider?.data else { return }
        let bytes = Array(data as Data)
        r.record("primary", [4, 12].map { x in Array(bytes[x..<(x + 4)]) })
        r.record("layout", [image.width, image.height])
        r.record("primary_and_width", [bytes[0], image.width])""",
        ("primary",), ("layout", "primary_and_width")),
}

# Records whose pixels may come from a picture that was no JPEG, or that are no pixels.
NEVER = {
    "a PNG written and read": b"""observe(written(bitmap(), "public.png" as CFString))""",
    "a JPEG and a PNG under one key": b"""for type in ["public.jpeg", "public.png"] { observe(written(bitmap(), type as CFString)) }""",
    "a JPEG drawn over a drawing": b"""let data = written(bitmap(), "public.jpeg" as CFString)
        let c = CGContext(data: nil, width: 4, height: 4, bitsPerComponent: 8, bytesPerRow: 0, space: s, bitmapInfo: i)!
        c.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        c.draw(CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithData(data as CFData, nil)!, 0, nil)!, in: CGRect(x: 0, y: 0, width: 2, height: 2))
        r.record("frame_0_drawn", Array(UnsafeBufferPointer(start: c.data!.assumingMemoryBound(to: UInt8.self), count: 4)))""",
    "a JPEG beside another picture in one record": b"""let jpeg = UIImage(data: UIImage(cgImage: bitmap()).jpegData(compressionQuality: 1)!)!
        r.record("frame_0_drawn", [drawn(jpeg.cgImage!), drawn(UIImage(named: "a")!.cgImage!)])""",
    "bytes of the probe's own written into JPEG pixels": b"""let c = CGContext(data: nil, width: 4, height: 4, bitsPerComponent: 8, bytesPerRow: 0, space: s, bitmapInfo: i)!
        c.draw(UIImage(data: UIImage(cgImage: bitmap()).jpegData(compressionQuality: 1)!)!.cgImage!, in: CGRect(x: 0, y: 0, width: 4, height: 4))
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        bytes[0] = 7
        r.record("frame_0_drawn", [bytes[0], bytes[1]])""",
}

# JPEG pixels `j` and PNG pixels `p` of the picture `jpeg`, and what the body records of them.
PIXELS = b"""let jpeg = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithData(written(bitmap(), "public.jpeg" as CFString) as CFData, nil)!, 0, nil)!
        let png = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithData(written(bitmap(), "public.png" as CFString) as CFData, nil)!, 0, nil)!
        let j = Array(jpeg.dataProvider!.data! as Data)
        let p = Array(png.dataProvider!.data! as Data)
        %s"""

# Ways a variable that holds JPEG pixels comes to hold others, each under the key "mixed".
MUTATIONS = {
    "an inout parameter": b"""func add(_ target: inout [UInt8], _ more: [UInt8]) { target += more }
        var both = j
        add(&both, p)
        r.record("mixed", both)""",
    "a mutating method": b"""var copy = j
        copy.replaceSubrange(0..<4, with: p[0..<4])
        r.record("mixed", copy)""",
    "a buffer of the variable": b"""var swapped = j
        swapped.withUnsafeMutableBytes { p.copyBytes(to: $0) }
        r.record("mixed", swapped)""",
    "a captured variable": b"""var target = j
        func change() { target.replaceSubrange(0..<4, with: p[0..<4]) }
        change()
        r.record("mixed", target)""",
    "an inout argument of code not known": b"""var target = j
        var more = p
        swap(&target, &more)
        r.record("mixed", target)""",
    "a pointer into a context": b"""let c = CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 0, space: s, bitmapInfo: i)!
        c.draw(jpeg, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        let memory = c.data!.assumingMemoryBound(to: UInt8.self)
        memcpy(memory, p, 4)
        r.record("mixed", [memory[0], memory[1]])""",
}

# Containers the source makes and fills with the pixels `%(x)s` of the picture `%(picture)s`: of the JPEG they
# keep the tolerance, of the PNG they are exact.
CONTEXT = b"CGContext(data: %s, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: s, bitmapInfo: i)!"
DRAW = b".draw(%(picture)s, in: CGRect(x: 0, y: 0, width: 1, height: 1))\n"
FILLS = {
    "a list made of the data": b"""r.record("mixed", [UInt8](%(picture)s.dataProvider!.data! as Data))""",
    "a list made by init": b"""r.record("mixed", [UInt8].init(%(x)s))""",
    "an empty list appended to": b"""var out = [Int]()
        for v in %(x)s { out.append(Int(v)) }
        r.record("mixed", out)""",
    "a buffer filled by subscript": b"""var out = [UInt8](repeating: 0, count: %(x)s.count)
        for k in 0..<%(x)s.count { out[k] = %(x)s[k] }
        r.record("mixed", out)""",
    "a buffer filled by copyBytes": b"""var out = [UInt8](repeating: 0, count: 4)
        %(x)s.copyBytes(to: &out, count: 4)
        r.record("mixed", out)""",
    "a buffer filled by memcpy": b"""var other = [UInt8](repeating: 0, count: 4)
        memcpy(&other, %(x)s, 4)
        r.record("mixed", other)""",
    "a buffer drawn into": b"""var out = [UInt8](repeating: 0, count: 4)
        let c = """ + CONTEXT % b"&out" + b"""
        c""" + DRAW + b"""r.record("mixed", out)""",
    "a buffer drawn into by its pointer": b"""var pixels = [UInt8](repeating: 0, count: 4)
        let c = """ + CONTEXT % b"pixels.withUnsafeMutableBytes { $0.baseAddress }" + b"""
        c""" + DRAW + b"""r.record("mixed", pixels)""",
    "a buffer written through its pointer": b"""var pixels = [UInt8](repeating: 0, count: 4)
        pixels.withUnsafeMutableBytes { %(x)s.copyBytes(to: $0) }
        r.record("mixed", pixels)""",
    "allocated memory": b"""let out = UnsafeMutablePointer<UInt8>.allocate(capacity: 4)
        out.initialize(repeating: 0, count: 4)
        out.initialize(from: %(x)s, count: 4)
        r.record("mixed", Array(UnsafeBufferPointer(start: out, count: 4)))""",
}

# Writes through the memory of a context that drew the JPEG, with pixels `p` of the PNG.
MEMORY = b"""let c = """ + CONTEXT % b"nil" + b"""
        c.draw(jpeg, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        let memory = c.data!.assumingMemoryBound(to: UInt8.self)
        %s
        r.record("mixed", [memory[0], memory[1]])"""
WRITES = {
    "a pointer moved by an operator": b"(memory + 4).pointee = p[0]",
    "a pointer advanced": b"memory.advanced(by: 4).pointee = p[0]",
    "a subscript of a moved pointer": b"(memory + 4)[0] = p[0]",
    "a second context on the same memory": b"""let second = """ + CONTEXT % b"c.data" + b"""
        second.draw(png, in: CGRect(x: 0, y: 0, width: 1, height: 1))""",
}

# A view recorded by its sample points, showing `%(x)s`, the picture of the JPEG or of the PNG.
SAMPLES = b"""r.samples("mixed", view, size: CGSize(width: 1, height: 1), points: [CGPoint(x: 0, y: 0)])"""
VIEWS = {
    "an image view": b"""let view = UIImageView(image: UIImage(cgImage: %(x)s))
        view.frame = CGRect(x: 0, y: 0, width: 1, height: 1)
        """,
    "an image set later": b"""let view = UIImageView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
        view.backgroundColor = .clear
        view.contentMode = .scaleToFill
        view.image = UIImage(cgImage: %(x)s)
        """,
    "a subview": b"""let view = UIView()
        let inner = UIImageView()
        view.addSubview(inner)
        inner.image = UIImage(cgImage: %(x)s)
        """,
    "the contents of a layer": b"""let view = UIView()
        view.layer.contents = %(x)s
        """,
    "a picture of jpegData": b"""let view = UIImageView(image: UIImage(data: UIImage(cgImage: %(x)s).jpegData(compressionQuality: 1)!))
        """,
}
# Views that show something else beside, or in place of, the JPEG.
OTHER_VIEWS = {
    "a background color": b"""let view = UIImageView(image: UIImage(cgImage: jpeg))
        view.backgroundColor = .red
        """,
    "a subview of another kind": b"""let view = UIImageView(image: UIImage(cgImage: jpeg))
        view.addSubview(UILabel())
        """,
    "a view of the probe's own": b"""let view = Chart(UIImage(cgImage: jpeg))
        """,
    "nothing": b"""let view = UIView()
        """,
    "a PNG under the key of a record of the JPEG": b"""r.record("mixed", j)
        let view = UIImageView(image: UIImage(cgImage: png))
        """,
}


def sampled(view):
    return source(PIXELS % (view + SAMPLES))


# A destination spelled in other ways: its data `%(data)s` and the type `%(type)s` it writes.
DESTINATION = b"""%(before)s
        let data = %(data)s
        let destination = CGImageDestinationCreateWithData(data%(cast)s, %(type)s, 1, nil)!
        CGImageDestinationAddImage(destination, bitmap(), nil)
        CGImageDestinationFinalize(destination)
        observe(data as Data)"""
SPELLINGS = {
    "a uniform type": {b"before": b"", b"data": b"NSMutableData()", b"cast": b" as CFMutableData",
                       b"type": b"UTType.%s.identifier as CFString"},
    "a uniform type kept": {b"before": b"let kind = UTType.%s", b"data": b"NSMutableData()", b"cast": b" as CFMutableData",
                            b"type": b"kind.identifier as CFString"},
    "a mutable CFData": {b"before": b"", b"data": b"CFDataCreateMutable(nil, 0)!", b"cast": b"",
                         b"type": b"\"public.%s\" as CFString"},
}


def spelled(parts, kind):
    return source(DESTINATION % {name: part.replace(b"%s", kind) for name, part in parts.items()})


# Sizes and counts that meet a pixel, each under the key "mixed".
NUMBERS = {
    "a size added to a pixel": b"""r.record("mixed", Int(j[0]) + jpeg.width)""",
    "the larger of a size and a pixel": b"""r.record("mixed", max(jpeg.width, Int(j[0])))""",
    "a count by reduce": b"""r.record("mixed", j.reduce(0) { $0 + ($1 > 128 ? 1 : 0) })""",
    "a count by a loop": b"""var n = 0
        for v in j { if v > 128 { n += 1 } }
        r.record("mixed", [Int(j[0]), n])""",
    "a count by a choice": b"""r.record("mixed", j.map { $0 > 128 ? 1 : 0 })""",
    "a count in a buffer": b"""var bins = [Int](repeating: 0, count: 2)
        for v in j { bins[v > 128 ? 1 : 0] += 1 }
        r.record("mixed", [bins[0], Int(j[0])])""",
    "a size beside pixels in a buffer": b"""var out = [Int](repeating: 0, count: 2)
        out[0] = Int(j[0])
        out[1] = jpeg.width
        r.record("mixed", out)""",
    "a buffer nothing fills": b"""let out = [Int](repeating: 0, count: 2)
        r.record("mixed", [Int(j[0])] + out)""",
    "a size added to a pixel read through a pointer": b"""let c = CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: s, bitmapInfo: i)!
        c.draw(jpeg, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        let memory = c.data!.assumingMemoryBound(to: UInt8.self)
        r.record("mixed", Int(memory[0]) + jpeg.width)""",
}

# What the same means leave of the JPEG: the cases above are exact for what they do, not for their form.
KEPT = {
    "an inout parameter": b"""func add(_ target: inout [UInt8], _ more: [UInt8]) { target += more }
        var both = j
        add(&both, j)
        r.record("mixed", both)""",
    "a method that reads": b"""r.record("mixed", j.filter { $0 > 0 })""",
    "a pixel scaled and moved": b"""r.record("mixed", [Int(j[0]) + 1, Int(j[1]) * 2])""",
    "a pointer moved by a size": b"""let c = CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 0, space: s, bitmapInfo: i)!
        c.draw(jpeg, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        let base = c.data!.assumingMemoryBound(to: UInt8.self)
        r.record("mixed", Array(UnsafeBufferPointer(start: base + jpeg.bytesPerRow, count: jpeg.width)))""",
}

ROW = [20, 20, 20, 255, 20, 20, 20, 255, 230, 230, 230, 255]


def source(body):
    return PROBE % body


class Forms(unittest.TestCase):
    def judged(self, text, key, golden, actual, kind=None):
        return compare.compare_documents(doc(rec(key, golden, kind)), doc(rec(key, actual, kind)),
                                         jpeg=compare.jpeg_fields("M/A/p", text))

    def assert_exact(self, text, key):
        self.assertTrue(self.judged(text, key, [100], [101]), "%s was judged loosely" % key)

    def test_each_form_passes_at_two_steps_and_nothing_more(self):
        for name, (body, loose, exact) in FORMS.items():
            text = source(body)
            for key in loose:
                with self.subTest(form=name, key=key):
                    self.assertEqual(self.judged(text, key, [100, 100], [102, 98]), [])
                    self.assertEqual(self.judged(text, key, [0.0], [2 / 255 - 1e-9], "sample"), [])
                    self.assertTrue(self.judged(text, key, [100], [103]))
                    self.assertTrue(self.judged(text, key, [0.0], [3 / 255], "sample"))
                    self.assertTrue(self.judged(text, key, [[210, 60, 20, 255]], [[20, 60, 210, 255]]))
                    self.assertTrue(self.judged(text, key, [ROW], [ROW[4:] + ROW[-4:]]))
                    self.assertTrue(self.judged(text, key, [1.0], [1.5], "geometry"))
                    self.assertTrue(self.judged(text, key, ["a"], ["b"]))
                    self.assertTrue(self.judged(text, key, [100], [101.0]))

    def test_each_form_keeps_its_other_fields_exact(self):
        for name, (body, loose, exact) in FORMS.items():
            text = source(body)
            for key in exact:
                with self.subTest(form=name, key=key):
                    self.assert_exact(text, key)

    def test_pixels_that_may_be_of_no_jpeg_are_exact(self):
        for name, body in NEVER.items():
            with self.subTest(case=name):
                self.assert_exact(source(body), "frame_0_drawn")

    def test_a_variable_changed_by_what_is_not_followed_is_exact(self):
        for name, body in MUTATIONS.items():
            with self.subTest(form=name):
                self.assert_exact(source(PIXELS % body), "mixed")

    def test_a_size_or_a_count_that_meets_a_pixel_is_exact(self):
        for name, body in NUMBERS.items():
            with self.subTest(form=name):
                self.assert_exact(source(PIXELS % body), "mixed")

    def test_a_container_filled_from_the_jpeg_keeps_the_tolerance_and_from_the_png_is_exact(self):
        for name, body in FILLS.items():
            with self.subTest(form=name):
                of_jpeg = source(PIXELS % (body % {b"x": b"j", b"picture": b"jpeg"}))
                self.assertEqual(self.judged(of_jpeg, "mixed", [100], [102]), [])
                self.assertTrue(self.judged(of_jpeg, "mixed", [100], [103]))
                self.assert_exact(source(PIXELS % (body % {b"x": b"p", b"picture": b"png"})), "mixed")

    def test_a_write_through_memory_leaves_the_record_exact(self):
        for name, body in WRITES.items():
            with self.subTest(form=name):
                self.assert_exact(source(PIXELS % (MEMORY % body)), "mixed")
        self.assertEqual(self.judged(source(PIXELS % (MEMORY % b"(memory + 4).pointee = j[0]")), "mixed", [100], [102]), [])

    def test_a_destination_in_other_spellings_keeps_a_jpeg_and_not_a_png(self):
        for name, parts in SPELLINGS.items():
            for key in ("frame_0_provider", "frame_0_drawn"):
                with self.subTest(form=name, key=key):
                    jpeg = spelled(parts, b"jpeg")
                    self.assertEqual(self.judged(jpeg, key, [100], [102]), [])
                    self.assertTrue(self.judged(jpeg, key, [100], [103]))
                    self.assert_exact(spelled(parts, b"png"), key)

    def test_sample_points_of_a_view_take_the_origin_of_what_it_shows(self):
        for name, body in VIEWS.items():
            with self.subTest(form=name):
                # Only jpegData makes a JPEG of the PNG.
                of_jpeg = sampled(body % {b"x": b"jpeg"})
                self.assertIs(jpeg_flow.holds(of_jpeg, "mixed"), True)
                self.assertEqual(self.judged(of_jpeg, "mixed", [0.0], [2 / 255 - 1e-9], "sample"), [])
                self.assertTrue(self.judged(of_jpeg, "mixed", [0.0], [3 / 255], "sample"))
                of_png = sampled(body % {b"x": b"png"})
                self.assertIs(jpeg_flow.holds(of_png, "mixed"), name == "a picture of jpegData")

    def test_sample_points_of_a_view_that_shows_anything_else_are_exact(self):
        for name, body in OTHER_VIEWS.items():
            with self.subTest(form=name):
                text = sampled(body)
                self.assertIs(jpeg_flow.holds(text, "mixed"), False)
                self.assertTrue(self.judged(text, "mixed", [100], [101]))

    def test_the_same_means_keep_pixels_of_one_jpeg(self):
        for name, body in KEPT.items():
            with self.subTest(form=name):
                self.assertEqual(self.judged(source(PIXELS % body), "mixed", [100], [102]), [])

    def test_a_source_that_does_not_parse_stops(self):
        with self.assertRaises(jpeg_flow.Failed):
            jpeg_flow.holds(b'func probe_A_B_c(_ r: Recorder) { r.record("jpeg", ', "jpeg")

    def test_a_report_of_another_form_stops(self):
        for output in (b"", b"[]", b'{"format": 2, "records": []}', b'{"format": 1}',
                       b'{"format": 1, "records": [{"key": ["a"], "jpeg": 1, "empty": false}]}',
                       b'{"format": 1, "records": [{"key": [1], "jpeg": true, "empty": false}]}'):
            with self.assertRaises(jpeg_flow.Failed, msg=output):
                jpeg_flow.parse(output)

    def test_a_record_compared_with_no_fields_of_a_jpeg_is_compared_by_its_kind(self):
        golden, actual = rec("k", [100]), rec("k", [101])
        for none in (None, False):
            out = []
            compare.compare_record(golden, actual, "case", out, system_font=False, jpeg=none)
            self.assertEqual(len(out), 1, out)

    def test_a_key_no_record_gives_is_left_to_the_literal_rule(self):
        self.assertIsNone(jpeg_flow.holds(source(FORMS["a literal under keys of its own"][0]), "rows_count_x"))
        self.assertIsNone(jpeg_flow.holds(b'let data = Data(base64Encoded: "/9j/4AAQ")', "rows"))


class Judged(Case):
    def judged(self, kind, body, actual):
        self.tree.write(self.tree.source("M/A/p", kind), source(body).decode())
        for path, value in ((self.tree.golden_path("M/A/p", kind), 100), (self.tree.result_path("M/A/p", kind), actual)):
            self.tree.document(path, "M/A/p", kind, records=[{"key": "quadrants", "value": [value]}])
        return judge.judge_probe(self.tree.root, kind, "M/A/p", set(), self.tree.results)[0]

    def test_public_and_holdout_probes_are_judged_by_what_they_do_alike(self):
        body = FORMS["jpegData and sample points of a canvas"][0]
        for kind in (PUBLIC, HOLDOUT):
            self.assertEqual(self.judged(kind, body, 102), "PASS")
            self.assertEqual(self.judged(kind, body, 103), "FAIL")
            self.assertEqual(self.judged(kind, NEVER["a PNG written and read"], 101), "FAIL")

    def test_a_tool_that_cannot_answer_stops_the_judge(self):
        def failing(text, key):
            raise jpeg_flow.Failed("tools/jpeg-flow ended with status 1")
        with unittest.mock.patch.object(jpeg_flow, "holds", failing):
            with self.assertRaisesRegex(judge.ConformError, "ended with status 1"):
                self.judged(PUBLIC, FORMS["jpegData and sample points of a canvas"][0], 101)


if __name__ == "__main__":
    unittest.main()
